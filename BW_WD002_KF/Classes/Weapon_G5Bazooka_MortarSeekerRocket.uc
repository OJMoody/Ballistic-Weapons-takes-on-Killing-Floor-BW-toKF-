//=============================================================================
// Weapon_G5Bazooka_MortarSeekerRocket
//
// Laser-guided mortar projectile.
// Extends the G5 seeker rocket, retaining its damage hull,
// impact handling and seeker guidance.
//
// Original author: Nolan "Dark Carnour" Richert.
// Original copyright (c) 2005 RuneStorm.
//=============================================================================

class Weapon_G5Bazooka_MortarSeekerRocket extends Weapon_G5Bazooka_SeekerRocket;


//=============================================================================
// VARIABLES
//=============================================================================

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
        bPeaking, bFlyOff, MortarPhase;
}


//=============================================================================
// MORTAR TARGET INITIALIZATION
//=============================================================================

function SetMortarTarget(vector Loc, bool bGuided)
{
    LastLoc = Loc;
    bSeeking = bGuided;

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

    // Phase 2: Descend towards the current seeker destination.
    else if (MortarPhase == 2)
    {
        if (Speed < MaxSpeed)
            Speed = FMin(MaxSpeed, Speed + AccelSpeed * DT);
    }

    if (Speed > MaxSpeed / 2)
        bCanHitOwner = true;

    if (MortarPhase == 1)
        V = vect(0,0,1);
    else if (MortarPhase == 2)
        V = LastLoc - Location;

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