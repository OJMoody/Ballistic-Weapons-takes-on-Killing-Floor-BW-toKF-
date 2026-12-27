 //=============================================================================
 // Weapon_G5Bazooka_SeekerRocket
 //
 // KF1 port of the original G5SeekerRocket.
 //
 // A G5 rocket that can be guided to a given point.
 //
 // Original author: Nolan "Dark Carnivour" Richert.
 // Original copyright (c) 2006 RuneStorm.
 //=============================================================================

class Weapon_G5Bazooka_SeekerRocket extends Weapon_G5Bazooka_Rocket;


//=============================================================================
// VARIABLES
//=============================================================================

var vector LastLoc;
var() float TurnRate;
var() bool bSeeking;
var bool bHasImpacted;

var Weapon_G5Bazooka_SeekerDamageHull DamageHull;


//=============================================================================
// REPLICATION
//=============================================================================

replication
{
    reliable if (Role == ROLE_Authority)
        LastLoc, bSeeking;
}


//=============================================================================
// PROJECTILE INITIALIZATION
//=============================================================================

simulated function InitProjectile()
{
    Super.InitProjectile();

    if (Role == ROLE_Authority && DamageHull == None)
    {
        DamageHull = Spawn(
            class'Weapon_G5Bazooka_SeekerDamageHull',
            Instigator,
            ,
            Location,
            Rotation
        );

        if (DamageHull != None)
            DamageHull.SetBase(Self);
    }
}


//=============================================================================
// DAMAGE
//=============================================================================

event TakeDamage(
    int Damage,
    Pawn EventInstigator,
    vector HitLocation,
    vector Momentum,
    class<DamageType> DamageType,
    optional int HitIndex
)
{
    if
    (
        class<BallisticDamageType>(DamageType) != None
        &&
        !class<BallisticDamageType>(DamageType).default.bDetonatesBombs
    )
        return;

    if (Damage < 5)
        return;

    Explode(Location, Normal(Velocity));
}


//=============================================================================
// COLLISION FILTER
//=============================================================================

simulated function ProcessTouch(Actor Other, Vector HitLocation)
{
    if
    (
        Weapon_G5Bazooka_SeekerDamageHull(Other) != None
        &&
        (
            Other == DamageHull
            ||
            DamageHull == None
        )
    )
        return;

    Super.ProcessTouch(Other, HitLocation);
}


//=============================================================================
// WALL IMPACT
//=============================================================================

function HitWall(vector HitNormal, Actor Wall)
{
    if
    (
        Weapon_G5Bazooka_SeekerDamageHull(Wall) != None
        &&
        (
            Wall == DamageHull
            ||
            DamageHull == None
        )
    )
        return;

    if (DamageHull != None)
    {
        DamageHull.SetBase(None);
        DamageHull.SetOwner(None);
        DamageHull.Destroy();
        DamageHull = None;
    }

    if (!Wall.bStatic && !Wall.bWorldGeometry)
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

        bHasImpacted = True;
        bSeeking = False;

        MakeNoise(1.0);
        return;
    }

    MakeNoise(1.0);

    Damage *= 1 + FClamp(default.LifeSpan - (LifeSpan + ArmingDelay), 0, 0.5);

    Explode(Location + ExploWallOut * HitNormal, HitNormal);

    HurtWall = None;
}


//=============================================================================
// DESTRUCTION
//=============================================================================

simulated event Destroyed()
{
    if (DamageHull != None)
        DamageHull.Destroy();

    Super.Destroyed();
}


//=============================================================================
// TARGET LOCATION
//=============================================================================

function SetTargetLocation(vector Loc)
{
    if (bHasImpacted)
        return;

    LastLoc = Loc;
    bSeeking = True;
}


//=============================================================================
// GUIDANCE
//=============================================================================

simulated function Tick(float DT)
{
    local vector V, X, Y, Z;
    local rotator R, AxisDir;
    local float TurnNeeded;

    if (bExploded)
        Destroy();

    if (Speed < MaxSpeed)
        Speed = FMin(MaxSpeed, Speed + AccelSpeed * DT);

    if (bSeeking)
    {
        V = LastLoc - Location;

        X = Normal(Velocity);
        Y = Normal(V cross Velocity);
        Z = Normal(X cross Y);

        AxisDir = OrthoRotation(X, Y, Z);

        TurnNeeded = Acos(
            Normal(V) Dot Normal(Velocity)
        ) * (32768 / Pi);

        R.Pitch = FMin(TurnRate * DT, TurnNeeded);

        GetAxes(R, X, Y, Z);

        X = X >> AxisDir;
        Y = Y >> AxisDir;
        Z = Z >> AxisDir;

        R = OrthoRotation(X, Y, Z);

        Velocity = Normal(Vector(R)) * Speed;

        if
        (
            Normal(Velocity) Dot Normal(V) > 0.6
            &&
            VSize(V) < Speed * 0.1
        )
            bSeeking = False;
    }

    R = Rotator(Velocity);
    R.Roll = Rotation.Roll;

    SetRotation(R);
}


//=============================================================================
// DEFAULT PROPERTIES
//=============================================================================

defaultproperties
{
    TurnRate=20000.000000

    ImpactDamage=45.000000

    AccelSpeed=2500.000000
    Speed=500.000000
    MaxSpeed=6500.000000

    LifeSpan=0.000000
}