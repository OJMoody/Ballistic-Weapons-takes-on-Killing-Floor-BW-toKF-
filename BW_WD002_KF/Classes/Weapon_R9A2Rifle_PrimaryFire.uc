class Weapon_R9A2Rifle_PrimaryFire extends BallisticInstantFire;

var BUtil.FullSound FreezeFireSound, LaserFireSound;
var int HeatPerShot;


simulated function UpdateR9MuzzleFlash()
{
    local Weapon_R9A2Rifle_Main R9;
    local BallisticWeapon BW;
    local class<Emitter> NewFlashClass;
    local name FlashBone;

    R9 = Weapon_R9A2Rifle_Main(Weapon);
    BW = BallisticWeapon(Weapon);

    if (R9 == None || BW == None)
        return;

    // Select the required first-person muzzle flash.
    if (R9.CurrentWeaponMode == 0)
        NewFlashClass = class'BW_Core_KF.IceDartMuzzleFlash';
    else
        NewFlashClass = class'BW_WD002_KF.Weapon_R9A2Rifle_FlashEmitter';

    // No replacement needed if the selected class is unchanged.
    if (FlashEmitterClass == NewFlashClass)
        return;

    FlashEmitterClass = NewFlashClass;

    // Destroy the previously spawned first-person emitter.
    if (FlashEmitter != None)
    {
        FlashEmitter.Destroy();
        FlashEmitter = None;
    }

    // Recreate and attach the selected emitter.
    if (FlashEmitterClass != None)
    {
        FlashBone = BW.FlashBoneRight;

        FlashEmitter = Weapon.Spawn(FlashEmitterClass);

        if (FlashEmitter != None)
		{
			Weapon.AttachToBone(FlashEmitter, FlashBone);

			if (R9.CurrentWeaponMode == 0)
				FlashEmitter.SetDrawScale(FlashEmitter.default.DrawScale * 2.0);
		}
    }
}

function DoFireEffect()
{
    local Vector StartTrace;
    local Rotator R, Aim;
    local Weapon_R9A2Rifle_Main R9;
    local Weapon_R9A2Rifle_PrimaryIceProjectile IceProjectile;

    R9 = Weapon_R9A2Rifle_Main(Weapon);

    // Freeze mode: spawn the ice projectile.
    if (R9 != None && R9.CurrentWeaponMode == 0)
    {
        Instigator.MakeNoise(1.0);

        if (BallisticWeapon(Weapon).bBWThirdPersonCamera)
            StartTrace = Weapon.ThirdPersonActor.GetBoneCoords('TP_tip').Origin;
        else
            StartTrace = Instigator.Location + Instigator.EyePosition();

        Aim = AdjustAim(StartTrace, AimError);
        R = Rotator(Vector(Aim) + VRand() * FRand() * Spread);

        IceProjectile = Spawn(
            class'Weapon_R9A2Rifle_PrimaryIceProjectile',
            ,
            ,
            StartTrace,
            R
        );

        if (IceProjectile != None)
            IceProjectile.Instigator = Instigator;

        return;
    }

    // Heat Ray and Bullet modes retain the existing hitscan behaviour.
    Super.DoFireEffect();
}

function DoTrace(Vector Start, Rotator Dir)
{
    local Vector X, Y, Z, End, HitLocation, HitNormal, ArcEnd;
    local Actor Other;
    local KFWeaponAttachment WeapAttach;
    local Weapon_R9A2Rifle_Attachment R9Attachment;
    local Weapon_R9A2Rifle_Main R9;
    local array<int> HitPoints;
    local KFPawn HitPawn;
    local Pawn OtherPawn;
    local int HitDamage;

    MaxRange();

    //=============================================================
    // SELECT R9A2 TRACER
    //=============================================================

    R9 = Weapon_R9A2Rifle_Main(Weapon);
    R9Attachment = Weapon_R9A2Rifle_Attachment(Weapon.ThirdPersonActor);

    if (R9 != None && R9Attachment != None)
    {
        if (R9.CurrentWeaponMode == 1)
            R9Attachment.mTracerClass = R9Attachment.R9LaserTracerClass;
        else
            R9Attachment.mTracerClass = R9Attachment.R9StandardTracerClass;
    }

    //=============================================================
    // TRACE SETUP
    //=============================================================

    Weapon.GetViewAxes(X, Y, Z);

    if (Weapon.WeaponCentered())
        ArcEnd = (Instigator.Location + Weapon.EffectOffset.X * X + 1.5 * Weapon.EffectOffset.Z * Z);
    else
        ArcEnd = (Instigator.Location + Instigator.CalcDrawOffset(Weapon) + Weapon.EffectOffset.X * X + Weapon.Hand * Weapon.EffectOffset.Y * Y + Weapon.EffectOffset.Z * Z);

    X = Vector(Dir);
    End = Start + TraceRange * X;

    Other = Instigator.HitPointTrace(HitLocation, HitNormal, End, HitPoints, Start,, 1);

    //=============================================================
    // PROCESS HIT
    //=============================================================

    if (Other != None && Other != Instigator && Other.Base != Instigator)
    {
        WeapAttach = KFWeaponAttachment(Weapon.ThirdPersonActor);

        if (!Other.bWorldGeometry)
        {
            //=====================================================
            // UPDATE ATTACHMENT HIT INFORMATION
            //=====================================================

            if (WeapAttach != None && !Other.IsA('HitScanBlockingVolume'))
            {
                if (BallisticAttachment(WeapAttach) != None)
                    BallisticAttachment(WeapAttach).BallisticHitEffectClass = HitEffectClass;

                WeapAttach.UpdateHit(Other, HitLocation, HitNormal);
            }

            //=====================================================
            // CALCULATE DAMAGE
            //=====================================================

            HitDamage = DamageMax;

            if (R9 != None && R9.CurrentWeaponMode == 1)
                HitDamage = RandRange(50, 60);

            HitPawn = KFPawn(Other);
            OtherPawn = Pawn(Other);

            //=====================================================
            // HEAT RAY DAMAGE
            //=====================================================

            if (R9 != None && R9.CurrentWeaponMode == 1 && OtherPawn != None && OtherPawn.bProjTarget)
                HitDamage += R9.ManageHeatInteraction(OtherPawn, HeatPerShot);

            //=====================================================
            // APPLY DAMAGE
            //=====================================================

            if (HitPawn != None)
            {
                if (!HitPawn.bDeleteMe)
                    HitPawn.ProcessLocationalDamage(HitDamage, Instigator, HitLocation, Momentum * X, DamageType, HitPoints);
            }
            else
            {
                Other.TakeDamage(HitDamage, Instigator, HitLocation, Momentum * X, DamageType);
            }
        }
        else
        {
            //=====================================================
            // WORLD GEOMETRY HIT
            //=====================================================

            HitLocation = HitLocation + 2.0 * HitNormal;

            if (WeapAttach != None)
            {
                if (BallisticAttachment(WeapAttach) != None)
                    BallisticAttachment(WeapAttach).BallisticHitEffectClass = HitEffectClass;

                WeapAttach.UpdateHit(Other, HitLocation, HitNormal);
            }
        }
    }
    else
    {
        //=========================================================
        // MISS
        //=========================================================

        HitLocation = End;
        HitNormal = Normal(Start - End);
    }
}

simulated function PlayR9FireModeSound()
{
    local Weapon_R9A2Rifle_Main R9;

    R9 = Weapon_R9A2Rifle_Main(Weapon);

    if (R9 == None)
        return;

    switch (R9.CurrentWeaponMode)
    {
        case 0:
            class'BUtil'.static.PlayFullSound(Weapon, FreezeFireSound, true);
            break;

        case 1:
            class'BUtil'.static.PlayFullSound(Weapon, LaserFireSound, true);
            break;
    }
}


function PlayFiring()
{
    UpdateR9MuzzleFlash();

    Super.PlayFiring();

    PlayR9FireModeSound();
}


defaultproperties
{
    FreezeFireSound=(Sound=Sound'BWKF_WD002_R9A1_SN.R9A1.IceRelayExplode',Volume=0.700000,Radius=384.000000,Pitch=1.400000)
	LaserFireSound=(Sound=Sound'BWKF_WD002_R9A1_SN.R9A1.EnergyRelayExplode',Volume=3.000000,Radius=256.000000)
	DamageType=Class'KFMod.DamTypeM14EBR'
    HeatPerShot=20
	DamageMin=70
    DamageMax=80
    Momentum=10000.000000
    bPawnRapidFireAnim=True
    bAttachSmokeEmitter=True
    TransientSoundVolume=1.8
    FireSound=Sound'BWKF_WD002_R9A1_SN.R9A1.USSR-Fire'
    StereoFireSoundRef="BWKF_WD002_R9A1_SN.R9A1.USSR-Fire"
    NoAmmoSound=Sound'BWKF_Core_SN.Misc.DryRifle'
    FireForce="AssaultRifleFire"
    FireRate=0.3
    RecoilRate=0.1
    maxVerticalRecoilAngle=900
    maxHorizontalRecoilAngle=200
    TweenTime=0.025
    AmmoClass=Class'BW_WD002_KF.Weapon_R9A2Rifle_Ammo'
    AmmoPerFire=1
    BotRefireRate=0.350000
    FlashEmitterClass=Class'BW_WD002_KF.Weapon_R9A2Rifle_FlashEmitter'
    aimerror=30.000000
    Spread=0.015000
    SpreadStyle=SS_Random
    bWaitForRelease=True
    ShakeOffsetMag=(X=6.0,Y=3.0,Z=10.0)
    ShakeOffsetRate=(X=1000.0,Y=1000.0,Z=1000.0)
    ShakeOffsetTime=2.0
    ShakeRotMag=(X=75.0,Y=75.0,Z=250.0)
    ShakeRotRate=(X=10000.0,Y=10000.0,Z=10000.0)
    ShakeRotTime=3.0
    BrassClass=Class'BW_WD002_KF.Weapon_R9A2Rifle_Brass'
    bRandomPitchFireSound=false
}