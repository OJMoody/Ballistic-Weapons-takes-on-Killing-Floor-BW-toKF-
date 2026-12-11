class Weapon_RSDarkStar_PrimaryFire extends BallisticShotgunFire;

var bool bFlashEmitterScaled;

simulated function bool AllowFire()
{
    if (KFWeapon(Weapon).bIsReloading && KFWeapon(Weapon).MagAmmoRemaining < 2)
        return false;

    if (KFPawn(Instigator).SecondaryItem != None)
        return false;

    if (KFPawn(Instigator).bThrowingNade)
        return false;

    if (Level.TimeSeconds - LastClickTime > FireRate)
        LastClickTime = Level.TimeSeconds;

    if (KFWeapon(Weapon).MagAmmoRemaining < 1)
        return false;

    return true;
}

simulated function InitEffects()
{
    Super.InitEffects();

    if (FlashEmitter != None && !bFlashEmitterScaled)
    {
        // Rotate the first-person muzzle flash 180 degrees around yaw.
        FlashEmitter.SetRotation(FlashEmitter.Rotation + rot(0, 32768, 0));

        // Scale the first-person muzzle flash to 0.3.
        if (BallisticEmitter(FlashEmitter) != None)
        {
            BallisticEmitter(FlashEmitter).ScaleEmitter(FlashEmitter, 0.3);
        }

        bFlashEmitterScaled = true;
    }
}

simulated function DestroyEffects()
{
    Super.DestroyEffects();

    bFlashEmitterScaled = false;
}

defaultproperties
{
    AmmoClass=Class'BW_WD002_KF.Weapon_RSDarkStar_Ammo'
    ProjectileClass=Class'BW_WD002_KF.Weapon_RSDarkStar_ProjectileSlow'
    FlashEmitterClass=Class'BW_WD002_KF.Weapon_RSDarkStar_FlashEmitterSlow'

    ProjSpawnOffset=(X=80.000000,Y=0.000000,Z=0.000000)

    KickMomentum=(X=-45.000000,Z=10.000000)
    ProjPerFire=1
    AmmoPerFire=1
    bAttachSmokeEmitter=True
    TransientSoundVolume=2.0
    TransientSoundRadius=500.000000
    FireSound=Sound'BWKF_RSDS_SN.RSDS.Dark-Fire'
    FireRate=0.75
    FireAnimRate=1.0
    BotRefireRate=0.200000
    aimerror=1.000000
    Spread=100.0
    maxVerticalRecoilAngle=1200
    maxHorizontalRecoilAngle=400
    RecoilRate=0.1
}