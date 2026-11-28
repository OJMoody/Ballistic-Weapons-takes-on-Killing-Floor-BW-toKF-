//=============================================================================
// Weapon_A42SkrithPistol_Projectile
//
// KF1 port of the UT2004 A42 Skrith Pistol projectile.
//
//=============================================================================

class Weapon_A42SkrithPistol_Projectile extends BallisticProjectile;


//=============================================================================
// EFFECT INITIALIZATION
//=============================================================================

simulated function InitEffects()
{
    Super.InitEffects();

    if (Emitter(Trail) != None)
        class'BallisticEmitter'.static.ScaleEmitter(Emitter(Trail), DrawScale);
}


//=============================================================================
// DEFAULT PROPERTIES
//=============================================================================

defaultproperties
{
    WeaponClass=Class'BW_WD002_KF.Weapon_A42SkrithPistol'

    //ImpactManager=Class'BallisticProV55.IM_A42Projectile'
    //PenetrateManager=Class'BallisticProV55.IM_A42Projectile'

    bPenetrate=True
    bCheckHitSurface=True

    //TrailClass=Class'BallisticProV55.A42TrailEmitter'

    //MyRadiusDamageType=Class'BallisticProV55.DTA42Skrith'
    //MyDamageType=Class'BallisticProV55.DTA42Skrith'

    bUsePositionalDamage=True

    SplashManager=Class'BW_Core_KF.IM_ProjWater'

    LightType=LT_Steady
    LightEffect=LE_QuadraticNonIncidence
    LightHue=180
    LightSaturation=100
    LightBrightness=192.000000
    LightRadius=6.000000

    //StaticMesh=StaticMesh'BWKF_A42_SM.A42.A42Projectile'

    bDynamicLight=True

    //AmbientSound=Sound'BWKF_A42_SN.A73.A73ProjFly'

    LifeSpan=4.000000

    DrawScale3D=(Y=0.500000,Z=0.500000)

    SoundVolume=255
    SoundRadius=75.000000

    bFixedRotationDir=True
    RotationRate=(Roll=16384)
}