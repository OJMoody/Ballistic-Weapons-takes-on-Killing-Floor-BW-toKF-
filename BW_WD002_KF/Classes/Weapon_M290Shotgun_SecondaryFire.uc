class Weapon_M290Shotgun_SecondaryFire extends BallisticShotgunFire;

var bool bM290PredictedFireLocked;

simulated function InitEffects()
{
    Super.InitEffects();

    if (FlashEmitterLeft == None && FlashEmitterClass != None)
        FlashEmitterLeft = Weapon.Spawn(FlashEmitterClass);

    if (FlashEmitterLeft != None)
    {
        Weapon.AttachToBone(FlashEmitterLeft, 'TipL');
		FlashEmitterLeft.SetRelativeRotation(Rot(0, 32768, 0));
    }

    if (FlashEmitter != None)
    {
        Weapon.AttachToBone(FlashEmitter, 'TipR');
		FlashEmitter.SetRelativeRotation(Rot(0, 32768, 0));
    }
}

function FlashMuzzleFlash()
{
    if (Weapon == None || Weapon.Role < ROLE_Authority)
        return;

    if (Weapon_M290Shotgun_Main(Weapon).bM290FireRight)
    {
        if (FlashEmitter != None)
            FlashEmitter.Trigger(Weapon, Instigator);
    }
    else
    {
        if (FlashEmitterLeft != None)
            FlashEmitterLeft.Trigger(Weapon, Instigator);
    }
}

simulated function DestroyEffects()
{
    Super.DestroyEffects();

    if (FlashEmitterLeft != None)
    {
        FlashEmitterLeft.Destroy();
        FlashEmitterLeft = None;
    }
}

simulated function ClientPlayConfirmedFire(byte Barrel)
{
    if (Weapon == None || Weapon.Role == ROLE_Authority)
        return;
		
    if (Barrel == 2)
    {
        if (FlashEmitter != None)
            FlashEmitter.Trigger(Weapon, Instigator);
    }
    else
    {
        if (FlashEmitterLeft != None)
            FlashEmitterLeft.Trigger(Weapon, Instigator);
    }
	
	if (Instigator != None && Instigator.IsLocallyControlled())
		ShakeView();

    if (Instigator != None && Instigator.IsLocallyControlled() &&
		Instigator.IsFirstPerson() && StereoFireSound != None)
	{
		Weapon.PlayOwnedSound(StereoFireSound, SLOT_Interact,
			TransientSoundVolume * 0.85,, TransientSoundRadius, 1.0, false);
	}
	else
	{
		Weapon.PlayOwnedSound(FireSound, SLOT_Interact,
			TransientSoundVolume,, TransientSoundRadius, 1.0, false);
	}
}

simulated event ModeDoFire()
{
    local BallisticWeapon BW;
    local Weapon_M290Shotgun_Main M290;
    local int OldAmmo;
    local bool bWasFireRight;
    local byte ConfirmedBarrel;

    BW = BallisticWeapon(Weapon);
    M290 = Weapon_M290Shotgun_Main(BW);

    if (BW == None || M290 == None)
        return;

    OldAmmo = BW.MagAmmoRemaining;

    if (Weapon.Role < ROLE_Authority)
        bWasFireRight = M290.bM290PredictedFireRight;
    else
        bWasFireRight = M290.bM290FireRight;

    ConfirmedBarrel = 1;
    if (bWasFireRight)
        ConfirmedBarrel = 2;

    M290.bM290PredictedBarrel = ConfirmedBarrel;

    if (bWasFireRight)
    {
        FireAnim = 'FireRight';

        if (BW.MagAmmoRemaining <= 1)
            FireAnim = 'FireRightNoCock';

        M290.ThirdPersonFireBarrel = 2;
    }
    else
    {
        FireAnim = 'FireLeft';

        if (BW.MagAmmoRemaining <= 1)
            FireAnim = 'FireNoCock';

        M290.ThirdPersonFireBarrel = 1;
    }

    Super.ModeDoFire();

    if (Weapon.Role == ROLE_Authority && BW.MagAmmoRemaining < OldAmmo)
    {
        BW.PlayFireAnimation(FireAnim, FireAnimRate, TweenTime, 0);
        M290.ClientPlayM290FireEffects(ConfirmedBarrel);
    }

    if (Weapon.Role == ROLE_Authority && BW.MagAmmoRemaining < OldAmmo)
    {
        if (bWasFireRight)
        {
            M290.bOneBarrelFired = false;
            M290.ResetSecondaryFireAnim();
        }
        else
        {
            M290.bOneBarrelFired = true;
            M290.bM290FireRight = true;
        }
    }
}

simulated function PlayFiring()
{
    if (Weapon != None && Weapon.Role < ROLE_Authority &&
		Instigator != None && Instigator.IsLocallyControlled())
		bM290PredictedFireLocked = true;

	Super.PlayFiring();
	
    if (Weapon != None && Weapon.Role < ROLE_Authority &&
        Instigator != None && Instigator.IsLocallyControlled())
    {
        Weapon_M290Shotgun_Main(Weapon).bM290PredictedFireRight =
            (Weapon_M290Shotgun_Main(Weapon).bM290PredictedBarrel == 1);
    }
}

simulated function bool AllowFire()
{
    local BallisticWeapon BW;
    local Weapon_M290Shotgun_Main M290;
    local name AnimName;
    local float AnimFrame;
    local float AnimRate;
    local bool bAllowed;
    local bool bActionLocked;
    local bool bIsFireAnim;

    BW = BallisticWeapon(Weapon);
    M290 = Weapon_M290Shotgun_Main(Weapon);

    if (BW == None || M290 == None)
        return false;

    if (BW.IsHoldingMelee())
        return false;

    Weapon.GetAnimParams(0, AnimName, AnimFrame, AnimRate);

    bIsFireAnim = (AnimName == 'FireLeft' ||
               AnimName == 'FireRight' ||
               AnimName == 'FireNoCock' ||
               AnimName == 'FireRightNoCock' ||
               AnimName == 'SightFire' ||
               AnimName == 'SightFireLeft' ||
               AnimName == 'SightFireRight' ||
               AnimName == 'SightFireNoCock' ||
               AnimName == 'SightFireRightNoCock');

    bActionLocked = BW.IsActionLocked();

    if (bActionLocked && (!bIsFireAnim || Level.NetMode == NM_Standalone))
		return false;

    if (bBurstMode && bBurstComplete)
        return false;

    if (BW.MagAmmoRemaining <= 0)
    {
        BW.ReloadMeNow();
        return false;
    }

    if (Weapon.Role < ROLE_Authority &&
        Instigator != None && Instigator.IsLocallyControlled())
    {
        if (bM290PredictedFireLocked)
            return false;
    }

    bAllowed = Super(WeaponFire).AllowFire();

    return bAllowed;
}

defaultproperties
{
    AmmoClass=Class'BW_WD002_KF.Weapon_M290Shotgun_Ammo'
    ProjectileClass=Class'BW_Core_KF.BallisticShotgunProj'
    FlashEmitterClass=Class'BW_WD002_KF.Weapon_M290Shotgun_FlashEmitter'
	
	KickMomentum=(X=-45.000000,Z=10.000000)
    ProjPerFire=8
    AmmoPerFire=1
    bAttachSmokeEmitter=True
    TransientSoundVolume=2.0
    TransientSoundRadius=500.000000
    FireSoundRef="BWKF_WD002_M290_SN.M290.M290SingleFire"
    StereoFireSoundRef="BWKF_WD002_M290_SN.M290.M290SingleFire"
    NoAmmoSoundRef="KF_PumpSGSnd.SG_DryFire"
    FireRate=0.07
    FireAnimRate=1.0
	BotRefireRate=0.200000
    aimerror=1.000000
    Spread=1125.0
    maxVerticalRecoilAngle=1500
    maxHorizontalRecoilAngle=900
    ShakeOffsetMag=(X=6.0,Y=2.0,Z=10.0)
    ShakeOffsetRate=(X=1000.0,Y=1000.0,Z=1000.0)
    ShakeOffsetTime=3.0
    ShakeRotMag=(X=50.0,Y=50.0,Z=400.0)
    ShakeRotRate=(X=12500.0,Y=12500.0,Z=12500.0)
    ShakeRotTime=5.0
    bWaitForRelease=true
    bRandomPitchFireSound=true
}