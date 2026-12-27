//=============================================================================
// Weapon_G5Bazooka_MortarRocket
//
// KF1 port of the original Ballistic Weapons G5Mortar.
// Extends the standard G5 rocket while retaining its original
// mortar flight behaviour.
//
// Original author: Nolan "Dark Carnivour" Richert.
// Original copyright (c) 2005 RuneStorm.
//=============================================================================

class Weapon_G5Bazooka_MortarRocket extends Weapon_G5Bazooka_Rocket;


//=============================================================================
// VARIABLES
//=============================================================================

var vector Peak;
var vector MortarTarget;
var KFMonster MortarTargetActor;

var() float TurnRate;

var bool bPeaking;
var bool bFlyOff;

var float PhaseTime;
var byte MortarPhase;
var float BaseMortarSpeed;


//=============================================================================
// REPLICATION
//=============================================================================

replication
{
    reliable if (Role == ROLE_Authority)
        Peak, MortarTarget, MortarTargetActor,
        bPeaking, bFlyOff, MortarPhase;
}


//=============================================================================
// MORTAR TARGET INITIALIZATION
//=============================================================================

// Standard fixed-location mortar target.
function SetMortarTarget(vector Loc, bool bGuided)
{
    MortarTargetActor = None;
    MortarTarget = Loc;

    InitMortar();
}


// Priority mortar target that follows a Zed.
function SetMortarTargetActor(KFMonster Target)
{
    MortarTargetActor = Target;

    if (Target != None)
        MortarTarget = Target.Location;

    InitMortar();
}


//=============================================================================
// MORTAR FLIGHT INITIALIZATION
//=============================================================================

simulated function InitMortar()
{
    Acceleration = vect(0,0,0);

    BaseMortarSpeed = Speed;
    PhaseTime = 0;
    MortarPhase = 0;
    bPeaking = true;
    bFlyOff = false;

    Velocity = Vector(Rotation) * Speed;
}


//=============================================================================
// MORTAR FLIGHT
//=============================================================================

simulated function Tick(float DT)
{
    local vector V, X, Y, Z;
    local rotator R, AxisDir;
    local float TurnNeeded;

    if (bExploded)
    {
        Destroy();
        return;
    }

    PhaseTime += DT;

    // Phase 0: Initial forward launch.
    if (MortarPhase == 0)
    {
        Speed = BaseMortarSpeed;

        if (PhaseTime >= 0.15)
        {
            MortarPhase = 1;
            PhaseTime = 0;
        }
    }

    // Phase 1: Turn upwards and climb.
    else if (MortarPhase == 1)
    {
        Speed = BaseMortarSpeed;

        if (PhaseTime >= 2.0)
        {
            MortarPhase = 2;
            PhaseTime = 0;
            bPeaking = false;
        }
    }

    // Phase 2: Descend towards the destination.
    else if (MortarPhase == 2)
    {
        // Keep the destination updated while the target is alive.
        if (MortarTargetActor != None &&
            !MortarTargetActor.bDeleteMe &&
            MortarTargetActor.Health > 0)
        {
            MortarTarget = MortarTargetActor.Location;
        }

        if (Speed < MaxSpeed)
            Speed = FMin(MaxSpeed, Speed + AccelSpeed * DT);
    }

    if (Speed > MaxSpeed / 2)
        bCanHitOwner = true;

    if (MortarPhase == 1)
        V = vect(0,0,1);
    else if (MortarPhase == 2)
        V = MortarTarget - Location;

    if (MortarPhase != 0)
    {
        X = Normal(Velocity);
        Y = Normal(V cross Velocity);
        Z = Normal(X cross Y);

        AxisDir = OrthoRotation(X,Y,Z);

        TurnNeeded = Acos(Normal(V) Dot Normal(Velocity)) * (32768 / Pi);

        R.Pitch = FMin(TurnRate * DT, TurnNeeded);

        GetAxes(R, X, Y, Z);

        X = X >> AxisDir;
        Y = Y >> AxisDir;
        Z = Z >> AxisDir;

        R = OrthoRotation(X,Y,Z);

        Velocity = Normal(Vector(R)) * Speed;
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
    TurnRate=49152.000000

    AccelSpeed=850.000000
    Speed=1000.000000
    MaxSpeed=6000.000000
}