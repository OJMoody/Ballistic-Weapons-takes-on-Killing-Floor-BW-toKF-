class Weapon_A42SkrithPistol_PrimaryFire extends BallisticShotgunFire;

simulated event ModeDoFire()
{
    if (Weapon.GetFireMode(1).IsFiring())
        return;

    // Don't reset the recharge timer when there isn't enough charge.
    if (!AllowFire())
        return;

    if (FRand() > 0.5)
        FireAnim = 'Fire';
    else
        FireAnim = 'Fire2';

    Weapon_A42SkrithPistol_Main(Weapon).NextAmmoTickTime = Level.TimeSeconds + 2;

    Super.ModeDoFire();

    // Consume the remaining two units for this three-ammo shot.
    if (Weapon.Role == ROLE_Authority)
        Weapon_A42SkrithPistol_Main(Weapon).MagAmmoRemaining -= AmmoPerFire - 1;
}

function DoFireEffect()
{
    local int OldLoad;

    OldLoad = Load;
    Load = 1;

    Super.DoFireEffect();

    Load = OldLoad;
}

//=============================================================================
// DEFAULT PROPERTIES
//=============================================================================

defaultproperties
{
    AmmoClass=Class'BW_WD002_KF.Weapon_A42SkrithPistol_Ammo'
    ProjectileClass=Class'BW_WD002_KF.Weapon_A42SkrithPistol_Projectile'
    FlashEmitterClass=Class'BW_WD002_KF.Weapon_A42SkrithPistol_FlashEmitter'

    ProjSpawnOffset=(X=80.000000,Y=0.000000,Z=0.000000)
	bWaitForRelease=False

    KickMomentum=(X=0.000000,Z=0.000000)
    ProjPerFire=1
    AmmoPerFire=3
    bAttachSmokeEmitter=True
    TransientSoundVolume=2.0
    TransientSoundRadius=500.000000
    FireSoundRef="BWKF_A42_SN.A42.A42-Fire"
    StereoFireSoundRef="BWKF_A42_SN.A42.A42-Fire"
    FireRate=0.2
    FireAnimRate=1.0
    BotRefireRate=0.200000
    aimerror=1.000000
    Spread=32.0
    maxVerticalRecoilAngle=300
    maxHorizontalRecoilAngle=200

    ShakeOffsetMag=(X=2.0,Y=1.0,Z=3.0)
    ShakeOffsetRate=(X=1000.0,Y=1000.0,Z=1000.0)
    ShakeOffsetTime=1.5

    ShakeRotMag=(X=15.0,Y=15.0,Z=100.0)
    ShakeRotRate=(X=12500.0,Y=12500.0,Z=12500.0)
    ShakeRotTime=2.0
    bRandomPitchFireSound=False
}