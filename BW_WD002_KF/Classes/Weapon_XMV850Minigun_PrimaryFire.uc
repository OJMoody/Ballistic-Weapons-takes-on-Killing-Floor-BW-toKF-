class Weapon_XMV850Minigun_PrimaryFire extends BallisticInstantFire;

//=============================================================================
// MINIGUN SPIN-UP
//=============================================================================

var float SpinStartTime;
var float FirstShotDelay[3];

var bool bHasStartedFiring;


//=============================================================================
// FIRING ANIMATIONS
//=============================================================================

var bool bFireStartPlaying;
var bool bFireLoopPlaying;

var() name FireStartAnim;

//=============================================================================
// PRIMARY FIRE
//=============================================================================

function PlayFiring()
{
    local float RandPitch;
    local BallisticWeapon BW;

    BW = BallisticWeapon(Weapon);

    if (BW != None && BW.bDualWeapon)
        bLastDualFireLeft = bDualFireLeft;

    if (!bSkipFireAnimation && Weapon.Mesh != None && (BW == None || (!BW.bIsReloading && !BW.bBallisticReload)))
    {
        if (FireCount > 0)
        {
            if (KFWeap.bAimingRifle)
            {
                if (BW != None && BW.bDualWeapon)
                    BW.PlayDualFireAnimation(bLastDualFireLeft);
                else if (Weapon.HasAnim(FireLoopAimedAnim))
                    Weapon.PlayAnim(FireLoopAimedAnim, FireLoopAnimRate, 0.0);
                else if (Weapon.HasAnim(FireAimedAnim))
                    PlayWeaponFireAnimation(FireAimedAnim, FireAnimRate, TweenTime);
                else
                    PlayWeaponFireAnimation(FireAnim, FireAnimRate, TweenTime);
            }
            else
            {
                if (BW != None && BW.bDualWeapon)
                    BW.PlayDualFireAnimation(bLastDualFireLeft);
                else if (Weapon.HasAnim(FireLoopAnim))
                    PlayWeaponFireAnimation(FireLoopAnim, FireLoopAnimRate, 0.0);
                else
                    PlayWeaponFireAnimation(FireAnim, FireAnimRate, TweenTime);
            }
        }
        else
        {
            if (KFWeap.bAimingRifle)
            {
                if (BW != None && BW.bDualWeapon)
                    BW.PlayDualFireAnimation(bLastDualFireLeft);
                else if (Weapon.HasAnim(FireAimedAnim))
                    Weapon.PlayAnim(FireAimedAnim, FireAnimRate, TweenTime);
                else
                    Weapon.PlayAnim(FireAnim, FireAnimRate, TweenTime);
            }
            else
            {
                if (BW != None && BW.bDualWeapon)
                    BW.PlayDualFireAnimation(bLastDualFireLeft);
                else
                    Weapon.PlayAnim(FireAnim, FireAnimRate, TweenTime);
            }
        }
    }

    if (Weapon.Instigator != None && Weapon.Instigator.IsLocallyControlled() && Weapon.Instigator.IsFirstPerson() && StereoFireSound != None)
    {
        if (bRandomPitchFireSound)
        {
            RandPitch = FRand() * RandomPitchAdjustAmt;

            if (FRand() < 0.5)
                RandPitch *= -1.0;
        }

        Weapon.PlayOwnedSound(StereoFireSound, SLOT_Interact, TransientSoundVolume * 0.85,, TransientSoundRadius, (1.0 + RandPitch), false);
    }
    else
    {
        if (bRandomPitchFireSound)
        {
            RandPitch = FRand() * RandomPitchAdjustAmt;

            if (FRand() < 0.5)
                RandPitch *= -1.0;
        }

        Weapon.PlayOwnedSound(FireSound, SLOT_Interact, TransientSoundVolume,, TransientSoundRadius, (1.0 + RandPitch), false);
    }

    ClientPlayForceFeedback(FireForce);

    ShakeView();

    FireCount++;

    if (BW != None && BW.bDualWeapon)
        bDualFireLeft = !bDualFireLeft;
}

simulated event ModeDoFire()
{
    local Weapon_XMV850Minigun_Main XMV;
    local float ShotInterval;
    local float SpinFraction;
    local float RemainingDelay;

    XMV = Weapon_XMV850Minigun_Main(Weapon);

    if (XMV == None)
        return;

    if (!AllowFire())
        return;

    // Begin spinning when primary fire is first pressed.
    if (!XMV.bPrimarySpinning)
    {
        XMV.bPrimarySpinning = true;
        bHasStartedFiring = false;

        // Calculate how much of the spin-up is already complete.
        SpinFraction = FClamp(XMV.BarrelSpeed / XMV.RotationSpeeds[XMV.CurrentWeaponMode], 0.0, 1.0);

        RemainingDelay = FirstShotDelay[XMV.CurrentWeaponMode] * (1.0 - SpinFraction);

        // Account for the existing barrel speed.
        SpinStartTime = Level.TimeSeconds - (FirstShotDelay[XMV.CurrentWeaponMode] - RemainingDelay);

        if (RemainingDelay > 0.0)
        {
            bFireStartPlaying = true;
            bFireLoopPlaying = false;

            Weapon.PlayAnim(FireStartAnim, 1.0 / FMax(RemainingDelay, 0.01), 0.0);
        }
    }

    // Wait for the remaining spin-up time.
    if (!bHasStartedFiring)
    {
        if (Level.TimeSeconds - SpinStartTime < FirstShotDelay[XMV.CurrentWeaponMode])
        {
            NextFireTime = Level.TimeSeconds + 0.01;
            return;
        }
    }

    if (!bHasStartedFiring)
    {
        bHasStartedFiring = true;
        bFireStartPlaying = false;
        bFireLoopPlaying = true;

        Weapon.LoopAnim(FireLoopAnim, 1.0, 0.0);
    }

    // Calculate the firing interval from the current barrel speed.
    ShotInterval = 1.0 / FMax(XMV.BarrelSpeed * 60.0, 1.0);

    super.ModeDoFire();

    NextFireTime = Level.TimeSeconds + ShotInterval;
}


//=============================================================================
// RECOIL
//=============================================================================

simulated function HandleRecoil(float Rec)
{
    local rotator NewRecoilRotation;
    local KFPlayerController KFPC;
    local KFPawn KFPwn;
    local vector AdjustedVelocity;
    local float AdjustedSpeed;

    if (Instigator != None)
    {
        KFPC = KFPlayerController(Instigator.Controller);
        KFPwn = KFPawn(Instigator);
    }

    if (KFPC == None || KFPwn == None)
        return;

    if (!KFPC.bFreeCamera)
    {
        if (Weapon.GetFireMode(0).bIsFiring || (DeagleAltFire(Weapon.GetFireMode(1)) != None && DeagleAltFire(Weapon.GetFireMode(1)).bIsFiring))
        {
            NewRecoilRotation.Pitch = RandRange(maxVerticalRecoilAngle * 0.5, maxVerticalRecoilAngle);
            NewRecoilRotation.Yaw = RandRange(maxHorizontalRecoilAngle * 0.5, maxHorizontalRecoilAngle);

            // Randomise vertical recoil direction.
            if (Rand(2) == 1)
                NewRecoilRotation.Pitch *= -1;

            // Randomise horizontal recoil direction.
            if (!bRecoilRightOnly && Rand(2) == 1)
                NewRecoilRotation.Yaw *= -1;

            if (RecoilVelocityScale > 0)
            {
                if (Weapon.Owner != None && Weapon.Owner.Physics == PHYS_Falling &&
                    Weapon.Owner.PhysicsVolume.Gravity.Z > class'PhysicsVolume'.default.Gravity.Z)
                {
                    AdjustedVelocity = Weapon.Owner.Velocity;
                    AdjustedVelocity.Z = 0;
                    AdjustedSpeed = VSize(AdjustedVelocity);

                    NewRecoilRotation.Pitch += (AdjustedSpeed * RecoilVelocityScale * 0.5);
                    NewRecoilRotation.Yaw += (AdjustedSpeed * RecoilVelocityScale * 0.5);
                }
                else
                {
                    NewRecoilRotation.Pitch += (VSize(Weapon.Owner.Velocity) * RecoilVelocityScale);
                    NewRecoilRotation.Yaw += (VSize(Weapon.Owner.Velocity) * RecoilVelocityScale);
                }
            }

            NewRecoilRotation.Pitch += (Instigator.HealthMax / Instigator.Health * 5);
            NewRecoilRotation.Yaw += (Instigator.HealthMax / Instigator.Health * 5);
            NewRecoilRotation *= Rec;

            KFPC.SetRecoil(NewRecoilRotation, RecoilRate / (default.FireRate / FireRate));
        }
    }
}


//=============================================================================
// STOP PRIMARY FIRE
//=============================================================================

simulated function StopFiring()
{
    local Weapon_XMV850Minigun_Main XMV;

    XMV = Weapon_XMV850Minigun_Main(Weapon);

    if (XMV != None)
        XMV.bPrimarySpinning = false;

    if (bFireStartPlaying || bFireLoopPlaying)
        Weapon.PlayAnim(FireEndAnim, 1.0, 0.0);

    bFireStartPlaying = false;
    bFireLoopPlaying = false;
    bHasStartedFiring = false;
    SpinStartTime = 0;

    super.StopFiring();
}


defaultproperties
{
    bSkipFireAnimation=True

    FireStartAnim=FireStart
    FireLoopAnim=FireLoop
    FireEndAnim=FireEnd
	FirstShotDelay(0)=1.000000
	FirstShotDelay(1)=2.000000
	FirstShotDelay(2)=3.000000
	DamageType=Class'KFMod.DamTypeAK47AssaultRifle'
    DamageMin=15
    DamageMax=20
    Momentum=10000.000000
    bPawnRapidFireAnim=True
    bAttachSmokeEmitter=True
    TransientSoundVolume=1.8
    FireSound=Sound'BWKF_WD002_XMV_SN.XMV850.XMV-Fire-1'
    StereoFireSoundRef="BWKF_WD002_XMV_SN.XMV850.XMV-Fire-1"
    NoAmmoSound=Sound'KF_9MMSnd.9mm_DryFire'
    FireForce="AssaultRifleFire"
    FireRate=0.05
    RecoilRate=0.01
    maxVerticalRecoilAngle=100
    maxHorizontalRecoilAngle=200
    TweenTime=0.025
    AmmoClass=Class'BW_WD002_KF.Weapon_XMV850Minigun_Ammo'
    AmmoPerFire=1
    BotRefireRate=0.350000
    FlashEmitterClass=Class'BW_WD002_KF.Weapon_XMV850Minigun_FlashEmitter'
    aimerror=120.000000
    Spread=0.015000
    SpreadStyle=SS_Random
    bWaitForRelease=False
    ShakeOffsetMag=(X=6.0,Y=3.0,Z=10.0)
    ShakeOffsetRate=(X=1000.0,Y=1000.0,Z=1000.0)
    ShakeOffsetTime=2.0
    ShakeRotMag=(X=75.0,Y=75.0,Z=250.0)
    ShakeRotRate=(X=10000.0,Y=10000.0,Z=10000.0)
    ShakeRotTime=3.0
    BrassClass=Class'BW_WD002_KF.Weapon_M925Machinegun_Brass'
    bRandomPitchFireSound=false
}