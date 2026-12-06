class Weapon_MarlinEliteRifle_PrimaryFire extends BallisticInstantFire;

var name MarlinFireAnim;
var bool bGaussShot;
var() Sound GaussFireSound;

simulated function PlayFiring()
{
    local BallisticWeapon BW;
    local Sound OldFireSound, OldStereoFireSound;

    BW = BallisticWeapon(Weapon);

    if (BW != None)
    {
        if (BW.MagAmmoRemaining <= 0)
        {
            // Final round.
            if (KFWeap.bAimingRifle)
            {
                FireAimedAnim = 'SightFireEmpty';
                FireAnim = 'FireEmpty';
            }
            else
                FireAnim = 'FireEmpty';
        }
        else
        {
            // Normal shots.
            FireAimedAnim = 'SightFire';

            if (!KFWeap.bAimingRifle)
            {
                if (FRand() < 0.5)
                    FireAnim = 'Fire1';
                else
                    FireAnim = 'Fire2';
            }
        }
    }

    if (bGaussShot && GaussFireSound != None)
    {
        OldFireSound = FireSound;
        OldStereoFireSound = StereoFireSound;

        FireSound = GaussFireSound;
        StereoFireSound = GaussFireSound;

        Super.PlayFiring();

        FireSound = OldFireSound;
        StereoFireSound = OldStereoFireSound;
    }
    else
        Super.PlayFiring();
}

function DoTrace(Vector Start, Rotator Dir)
{
    local Vector X,Y,Z, End, HitLocation, HitNormal, ArcEnd;
    local Actor Other;
    local KFWeaponAttachment WeapAttach;
    local array<int> HitPoints;
    local KFPawn HitPawn;
    local KFMonster HitMonster;

    MaxRange();

    Weapon.GetViewAxes(X, Y, Z);

    if (Weapon.WeaponCentered())
        ArcEnd = (Instigator.Location + Weapon.EffectOffset.X * X + 1.5 * Weapon.EffectOffset.Z * Z);
    else
        ArcEnd = (Instigator.Location + Instigator.CalcDrawOffset(Weapon) + Weapon.EffectOffset.X * X + Weapon.Hand * Weapon.EffectOffset.Y * Y + Weapon.EffectOffset.Z * Z);

    X = Vector(Dir);
    End = Start + TraceRange * X;
    Other = Instigator.HitPointTrace(HitLocation, HitNormal, End, HitPoints, Start,, 1);

    if (Other != None && Other != Instigator && Other.Base != Instigator)
    {
        WeapAttach = KFWeaponAttachment(Weapon.ThirdPersonActor);

        if (!Other.bWorldGeometry)
        {
            if (Other.IsA('Pawn'))
            {
                if (WeapAttach != None)
                {
                    if (BallisticAttachment(WeapAttach) != None)
                        BallisticAttachment(WeapAttach).BallisticHitEffectClass = HitEffectClass;

                    WeapAttach.UpdateHit(Other, HitLocation, HitNormal);
                }
            }
            else if (!Other.IsA('HitScanBlockingVolume') && !Other.IsA('ExtendedZCollision'))
            {
                if (WeapAttach != None)
                {
                    if (BallisticAttachment(WeapAttach) != None)
                        BallisticAttachment(WeapAttach).BallisticHitEffectClass = HitEffectClass;

                    WeapAttach.UpdateHit(Other, HitLocation, HitNormal);
                }
            }

            HitPawn = KFPawn(Other);

            if (HitPawn != None)
            {
                if (!HitPawn.bDeleteMe)
                    HitPawn.ProcessLocationalDamage(DamageMax, Instigator, HitLocation, Momentum * X, DamageType, HitPoints);
            }
            else
                Other.TakeDamage(DamageMax, Instigator, HitLocation, Momentum * X, DamageType);

            HitMonster = KFMonster(Other);

            if (bGaussShot && Weapon.Role == ROLE_Authority && HitMonster != None)
            {
                if (HitMonster.Health > 0)
                {
                    HitMonster.SetZapped(1.0, Instigator);

                    if (!HitMonster.bStunImmune
                        && HitMonster.Controller != None
                        && KFMonsterController(HitMonster.Controller) != None)
                    {
                        HitMonster.FlipOver();
                    }
                }
            }
        }
        else
        {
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
        HitLocation = End;
        HitNormal = Normal(Start - End);
    }
}

simulated event ModeDoFire()
{
    local BallisticWeapon BW;
    local Weapon_MarlinEliteRifle_Main Marlin;
    local float OriginalDamageMin;
    local float OriginalDamageMax;
    local class<DamageType> OriginalDamageType;
    local Weapon_MarlinEliteRifle_Attachment MarlinAttachment;

    BW = BallisticWeapon(Weapon);
    Marlin = Weapon_MarlinEliteRifle_Main(Weapon);

    bGaussShot = false;

    if (Marlin != None && Marlin.bGaussReady && AllowFire())
        bGaussShot = true;

    if (BW != None && BW.Role == ROLE_Authority
        && BW.Level.NetMode != NM_Standalone && AllowFire())
    {
        if (BW.MagAmmoRemaining == 1)
        {
            if (KFWeap != None && KFWeap.bAimingRifle)
                MarlinFireAnim = 'SightFireEmpty';
            else
                MarlinFireAnim = 'FireEmpty';
        }
        else if (KFWeap != None && KFWeap.bAimingRifle)
            MarlinFireAnim = 'SightFire';
        else if (Rand(2) == 0)
            MarlinFireAnim = 'Fire1';
        else
            MarlinFireAnim = 'Fire2';

        BW.ClientPlayFireAnimation(MarlinFireAnim, FireAnimRate, TweenTime, 0);
    }

    OriginalDamageMin = DamageMin;
    OriginalDamageMax = DamageMax;

    if (bGaussShot)
    {
        DamageMin *= 2.0;
        DamageMax *= 2.0;
		DamageType = class'DamTypeZEDGun';
    }
	
	if (BW != None && BW.Role == ROLE_Authority)
	{
		MarlinAttachment = Weapon_MarlinEliteRifle_Attachment(BW.ThirdPersonActor);

		if (MarlinAttachment != None)
			MarlinAttachment.bGauss = bGaussShot;
	}

    Super.ModeDoFire();

    DamageMin = OriginalDamageMin;
	DamageMax = OriginalDamageMax;
	DamageType = OriginalDamageType;

    if (bGaussShot && Marlin != None)
        Marlin.StartGaussCharging(2.0);

    bGaussShot = false;
}

function ServerPlayFiring()
{
    local Sound OldFireSound;

    if (bGaussShot && GaussFireSound != None)
    {
        OldFireSound = FireSound;
        FireSound = GaussFireSound;

        Super.ServerPlayFiring();

        FireSound = OldFireSound;
    }
    else
        Super.ServerPlayFiring();
}


defaultproperties
{
    GaussFireSound=Sound'BWKF_Marlin_SN.Marlin.Mar-GFire'
	
	DamageType=Class'KFMod.DamTypeWinchester'
    DamageMin=75
    DamageMax=90
    Momentum=10000
    bPawnRapidFireAnim=True
    bAttachSmokeEmitter=True
    TransientSoundVolume=1.8
    FireSound=Sound'BWKF_Marlin_SN.Marlin.Mar-Fire'
    StereoFireSoundRef="BWKF_Marlin_SN.Marlin.Mar-Fire"
    NoAmmoSound=Sound'KF_9MMSnd.9mm_DryFire'
    FireForce="AssaultRifleFire"
    FireRate=0.7
    FireAnimRate=1.0
    RecoilRate=0.1
    maxVerticalRecoilAngle=900
    maxHorizontalRecoilAngle=300
    TweenTime=0.025
    AmmoClass=Class'BW_WD002_KF.Weapon_MarlinEliteRifle_Ammo'
    AmmoPerFire=1
    BotRefireRate=0.350000
    FlashEmitterClass=Class'BW_WD002_KF.Weapon_MarlinEliteRifle_FlashEmitter'
    aimerror=60.000000
    Spread=0.015000
    SpreadStyle=SS_Random
    ShakeOffsetMag=(X=6.0,Y=3.0,Z=10.0)
    ShakeOffsetRate=(X=1000.0,Y=1000.0,Z=1000.0)
    ShakeOffsetTime=2.0
    ShakeRotMag=(X=75.0,Y=75.0,Z=250.0)
    ShakeRotRate=(X=10000.0,Y=10000.0,Z=10000.0)
    ShakeRotTime=3.0
    BrassClass=Class'BW_WD002_KF.Weapon_MarlinEliteRifle_Brass'
    bRandomPitchFireSound=False
    bWaitForRelease=True
	bBrassOnCock=True
}