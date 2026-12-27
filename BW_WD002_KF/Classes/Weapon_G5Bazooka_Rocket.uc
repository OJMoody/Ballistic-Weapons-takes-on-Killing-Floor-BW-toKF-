//=============================================================================
// Weapon_G5Bazooka_Rocket
//
// KF1 port of the original Ballistic Weapons G5Rocket.
//
// Original author: Nolan "Dark Carnivour" Richert.
// Original copyright (c) 2005 RuneStorm.
//=============================================================================

class Weapon_G5Bazooka_Rocket extends BallisticProjectile;


//=============================================================================
// VARIABLES
//=============================================================================

var float ImpactDamage;
var float ArmedImpactDamage;
var float ImpactMomentumTransfer;

var class<DamageType> ImpactDamageType;

var float ArmingDelay;

var bool bArmed;

delegate OnDie(Actor Cam);


//=============================================================================
// REPLICATION
//=============================================================================

replication
{
    reliable if (Role == ROLE_Authority)
        bArmed;
}


//=============================================================================
// PROJECTILE INITIALIZATION
//=============================================================================

simulated function InitProjectile()
{
    Super.InitProjectile();

    if (Role == ROLE_Authority)
        SetTimer(ArmingDelay, False);
}


//=============================================================================
// ARMING TIMER
//=============================================================================

simulated function Timer()
{
    if (StartDelay > 0)
    {
        Super.Timer();
        return;
    }

    if (Role == ROLE_Authority)
        bArmed = True;
}


//=============================================================================
// EXPLOSION
//=============================================================================

simulated function Explode(Vector HitLocation, Vector HitNormal)
{
    OnDie(Self);

    Damage *= 1 + FClamp(default.LifeSpan - (LifeSpan + ArmingDelay), 0, 0.5);

    Super.Explode(HitLocation, HitNormal);
}


//=============================================================================
// IMPACT DAMAGE
//=============================================================================

simulated function ApplyImpactEffect(Actor Other, Vector HitLocation)
{
    if (Instigator == None || Instigator.Controller == None)
        Other.SetDelayedDamageInstigatorController(InstigatorController);

    if (!bArmed)
    {
        class'BallisticDamageType'.static.GenericHurt(
            Other,
            ImpactDamage,
            Instigator,
            HitLocation,
            ImpactMomentumTransfer * Normal(Velocity),
            ImpactDamageType
        );
    }
    else
    {
        class'BallisticDamageType'.static.GenericHurt(
            Other,
            Damage,
            Instigator,
            HitLocation,
            MomentumTransfer * Normal(Velocity),
            MyDamageType
        );
    }
}


//=============================================================================
// IMPACT
//=============================================================================

simulated function bool Impact(Actor Other, Vector HitLocation)
{
    if (bArmed)
        return False;

    Destroy();
    return True;
}


//=============================================================================
// WALL IMPACT
//=============================================================================

simulated singular function HitWall(Vector HitNormal, Actor Wall)
{
    if
    (
        !Wall.bStatic &&
        !Wall.bWorldGeometry &&
        ((Mover(Wall) == None) || Mover(Wall).bDamageTriggered)
    )
    {
        if (Instigator == None || Instigator.Controller == None)
            Wall.SetDelayedDamageInstigatorController(InstigatorController);

        class'BallisticDamageType'.static.GenericHurt(
            Wall,
            Damage,
            Instigator,
            Location,
            MomentumTransfer * Normal(Velocity),
            MyDamageType
        );

        if (DamageRadius > 0 && Vehicle(Wall) != None && Vehicle(Wall).Health > 0)
        {
            Vehicle(Wall).DriverRadiusDamage(
                Damage,
                DamageRadius,
                InstigatorController,
                MyDamageType,
                MomentumTransfer,
                Location
            );
        }

        HurtWall = Wall;
    }

    if (!bArmed)
    {
        Velocity = 0.45 * (Velocity - 1.33 * HitNormal * (Velocity dot HitNormal));

        SetRotation(Rotator(Velocity));

        AccelSpeed *= 0.75;
        Acceleration = AccelSpeed * Normal(Velocity);

        MakeNoise(1.0);
        return;
    }
    else if (Role == ROLE_Authority)
    {
        MakeNoise(1.0);

        Damage *= 1 + FClamp(default.LifeSpan - (LifeSpan + ArmingDelay), 0, 0.5);

        Explode(Location + ExploWallOut * HitNormal, HitNormal);

        HurtWall = None;
    }
}


//=============================================================================
// DEFAULT PROPERTIES
//=============================================================================

defaultproperties
{
    ImpactDamage=100.000000
    ArmedImpactDamage=150.000000
    ImpactMomentumTransfer=60000.000000
    ArmingDelay=0.100000

    ImpactManager=Class'BW_WD002_KF.Weapon_G5Bazooka_ImpactManager'

    AccelSpeed=5000.000000

    TrailClass=Class'BW_WD002_KF.Weapon_G5Bazooka_TrailEmitter'
    TrailOffset=(X=-14.000000)

    ImpactDamageType=Class'KFMod.DamTypeM79GrenadeImpact'
    MyDamageType=Class'KFMod.DamTypeM79Grenade'
    MyRadiusDamageType=Class'KFMod.DamTypeM79Grenade'

    ShakeRadius=378.000000
    MotionBlurRadius=512.000000
    ShakeRotMag=(X=512.000000,Y=400.000000)
    ShakeRotRate=(X=3000.000000,Z=3000.000000)
    ShakeOffsetMag=(X=20.000000,Y=30.000000,Z=30.000000)
	ShakeRotTime=1.000000
    ShakeOffsetTime=0.100000

    Speed=4000.000000
    MaxSpeed=25000.000000
	Physics=PHYS_Projectile
	bCheckHitSurface=True
	bTrueBallistics=False

    Damage=120.000000
    DamageRadius=768.000000

    MomentumTransfer=75000.000000

    LightType=LT_Steady
    LightEffect=LE_QuadraticNonIncidence
    LightHue=25
    LightSaturation=100
    LightBrightness=200.000000
    LightRadius=15.000000

    StaticMesh=StaticMesh'BWKF_WD002_G5B_SM.pickups.G5_MainProj_SM'

    bDynamicLight=True
    bNetTemporary=False
    bUpdateSimulatedPosition=True

    AmbientSound=Sound'BWKF_WD002_G5B_SN.G5.G5-RocketFly'

    DrawScale=0.500000

    SoundVolume=192
    SoundRadius=128.000000

    bFixedRotationDir=True
    RotationRate=(Roll=32768)
}