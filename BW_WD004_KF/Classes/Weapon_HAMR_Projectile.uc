class Weapon_HAMR_Projectile extends BallisticProjectile;

var() Sound FlySound;

//=============================================================================
// INITIALISATION
//=============================================================================

simulated function PostBeginPlay()
{
    Super.PostBeginPlay();

    if (Level.NetMode != NM_DedicatedServer)
    {
        if (FlySound != None &&
            FastTrace(Location + Vector(Rotation) * 3000, Location))
        {
            PlaySound(FlySound, SLOT_None, 1.0,, 512,, false);
        }
    }
}

//=============================================================================
// MOVEMENT
//=============================================================================

simulated event Tick(float DT)
{
    local Rotator R;

    Super.Tick(DT);

    R.Roll = Rotation.Roll;
    SetRotation(Rotator(Velocity) + R);
}

//=============================================================================
// IMPACT
//=============================================================================

simulated event Landed(Vector HitNormal)
{
    HitWall(HitNormal, None);
}

simulated event HitWall(Vector HitNormal, Actor Wall)
{
    Explode(Location, HitNormal);
}

//=============================================================================
// DIRECT DAMAGE
//=============================================================================

simulated function Actor GetDamageVictim
(
    Actor Other,
    Vector HitLocation,
    Vector Dir,
    out float Dmg,
    optional out class<DamageType> DT
)
{
    Dmg = Damage + 50 * FMin(default.LifeSpan - LifeSpan, 0.4) / 0.4;
    DT = MyDamageType;

    return Other;
}

//=============================================================================
// DEFAULT PROPERTIES
//=============================================================================

defaultproperties
{
    StaticMesh=StaticMesh'BWKF_WD004_HAMR_SM.Artillery.Artillery-Projectile'
	
	FlySound=Sound'BWKF_WD004_HAMR_SN.HAMR.Art-FlyBy'
	ImpactManager=Class'BW_WD004_KF.Weapon_HAMR_ImpactManager'
	TrailClass=Class'BW_WD004_KF.Weapon_HAMR_TrailEmitter'
	
	
	MyDamageType=Class'KFMod.DamTypeSealSquealExplosion'
	MyRadiusDamageType=Class'KFMod.DamTypeSealSquealExplosion'
	
	bRandomStartRotaion=False
    bCheckHitSurface=True

    ShakeRadius=512.000000
    MotionBlurRadius=384.000000
    MotionBlurFactor=6.000000
    MotionBlurTime=8.000000

    ShakeRotMag=(X=512.000000,Y=400.000000,Z=350.000000)
    ShakeRotRate=(X=7000.000000,Y=7000.000000,Z=5500.000000)
    ShakeRotTime=8.000000

    ShakeOffsetMag=(X=30.000000,Y=30.000000,Z=30.000000)
    ShakeOffsetRate=(X=600.000000,Y=600.000000,Z=600.000000)
    ShakeOffsetTime=10.000000

    Speed=9000.000000
    MaxSpeed=9000.000000
    Damage=400.000000
    DamageRadius=384.000000
    MomentumTransfer=70000.000000

    Physics=PHYS_Falling
    DrawScale=0.300000
    SoundVolume=192
    SoundRadius=256.000000

    bFixedRotationDir=True
    bIgnoreTerminalVelocity=True
    RotationRate=(Roll=32768)
}