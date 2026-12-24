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

simulated singular function HitWall(vector HitNormal, actor Wall)
{
    Explode(Location + ExploWallOut * HitNormal, HitNormal);
}


//=============================================================================
// DEFAULT PROPERTIES
//=============================================================================

defaultproperties
{
    Damage=35.000000
	DamageRadius=32.000000
	Speed=2000.000000
	MaxSpeed=3000.000000
	StaticMesh=StaticMesh'BWKF_WD002_A42_SM.FlashEmitter.A42Projectile'

    ImpactManager=Class'BW_WD002_KF.Weapon_A42SkrithPistol_ImpactManager'
    bCheckHitSurface=True
    TrailClass=Class'BW_WD002_KF.Weapon_A42SkrithPistol_TrailEmitter'
    MyDamageType=Class'KFMod.DamTypeZEDGun'
    bUsePositionalDamage=True

    LightType=LT_Steady
    LightEffect=LE_QuadraticNonIncidence
    LightHue=180
    LightSaturation=100
    LightBrightness=192.000000
    LightRadius=6.000000
    bDynamicLight=True
	bTrueBallistics=False

    AmbientSound=Sound'BWKF_WD002_A42_SN.A42.A42-ProjFly'

    LifeSpan=4.000000

    DrawScale3D=(Y=0.500000,Z=0.500000)

    SoundVolume=255
    SoundRadius=75.000000

    bFixedRotationDir=True
    RotationRate=(Roll=16384)
}