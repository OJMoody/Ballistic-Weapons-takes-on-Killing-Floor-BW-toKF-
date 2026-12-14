//=============================================================================
// Weapon_RSDarkStar_FlameControl
//
// Manages Dark Star flame impacts, actor fires and surface fires.
// KF1 port based on RSDarkStar_FireControl.
//=============================================================================

class Weapon_RSDarkStar_FlameControl extends Info;

//=============================================================================
// FIRE ARRAYS
//=============================================================================

var array<BW_FuelPatch> FlameNodes;
var array<Weapon_RSDarkStar_SurfaceFire> GroundFires;


//=============================================================================
// SINGE TRACKING
//=============================================================================

struct SingeVictim
{
    var Pawn Vic;
    var int Burns;
    var float NextReduceTime;
};

var array<SingeVictim> SingeVictims;


//=============================================================================
// DELAYED FLAME HITS
//=============================================================================

struct FlameHit
{
    var Pawn Instigator;
    var vector HitLoc;
    var vector HitNorm;
    var float HitTime;
    var Actor HitActor;
};

var array<FlameHit> FlameHits;


//=============================================================================
// SURFACE IGNITION TRACKING
//=============================================================================

struct SingeSpot
{
    var vector Loc;
    var int Hits;
    var Weapon_RSDarkStar_SurfaceFire Fire;
};

var array<SingeSpot> SingeSpots;

replication
{
    reliable if (Role == ROLE_Authority)
        ClientSpawnScorch;
}


//=============================================================================
// INITIALIZATION
//=============================================================================

simulated function PostBeginPlay()
{
    Super.PostBeginPlay();

    if (Role == ROLE_Authority)
        SetTimer(0.4, true);
}


//=============================================================================
// GROUND FIRE DAMAGE
//=============================================================================

function Timer()
{
    local int i, k;
    local Actor Other;
    local array<Actor> Served;
    local vector Offset;
    local float XYDist;

    for (i = 0; i < GroundFires.Length; i++)
    {
        if (GroundFires[i] == None)
            continue;

        foreach CollidingActors(class'Actor', Other, 256, GroundFires[i].Location)
        {
            if (Other == None ||
                (Pawn(Other) == None && BW_FuelPatch(Other) == None))
                continue;

            Offset = Other.Location - GroundFires[i].Location;
            XYDist = VSize(Offset * vect(1,1,0));

            if (XYDist > GroundFires[i].CollisionRadius + Other.CollisionRadius ||
                Abs(Offset.Z) > GroundFires[i].CollisionHeight + Other.CollisionHeight)
                continue;

            for (k = 0; k < Served.Length; k++)
            {
                if (Served[k] == Other)
                    break;
            }

            if (k >= Served.Length)
            {
                GroundFires[i].Toast(Other);
                Served[Served.Length] = Other;
            }
        }
    }
}


//=============================================================================
// FLAME PROJECTILE AND DELAYED HIT
//=============================================================================

simulated function FireShot(
    vector Start,
    vector End,
    float Dist,
    bool bHit,
    vector HitNorm,
    Pawn InstigatedBy,
    Actor HitActor)
{
    local Weapon_RSDarkStar_FlameProjectile Proj;
    local int i;

    Proj = Spawn(
        class'Weapon_RSDarkStar_FlameProjectile',
        InstigatedBy,
        ,
        Start,
        Rotator(End - Start)
    );

    if (Proj != None)
    {
        Proj.Instigator = InstigatedBy;
        Proj.FireControl = self;
        Proj.InitFlame(End);
    }

    if (bHit)
    {
        i = FlameHits.Length;
        FlameHits.Length = i + 1;

        FlameHits[i].Instigator = InstigatedBy;
        FlameHits[i].HitLoc = End;
        FlameHits[i].HitNorm = HitNorm;
        FlameHits[i].HitTime = Level.TimeSeconds + Dist / 3600;
        FlameHits[i].HitActor = HitActor;
    }
}


//=============================================================================
// DARK STAR KILL ATTRIBUTION
//=============================================================================

function MarkDarkStarVictim(Pawn Victim, Pawn InstigatedBy)
{
    local int i;
    local Weapon_RSDarkStar_SoulMarker Marker;

    if (KFMonster(Victim) == None || InstigatedBy == None)
        return;

    // Reuse an existing marker if this Zed is already marked.
    for (i = 0; i < Victim.Attached.Length; i++)
    {
        Marker = Weapon_RSDarkStar_SoulMarker(Victim.Attached[i]);

        if (Marker != None)
        {
            Marker.SetAttribution(InstigatedBy);
            return;
        }
    }

    // Otherwise attach a new marker.
    Marker = Spawn(
        class'Weapon_RSDarkStar_SoulMarker',
        Victim,
        ,
        Victim.Location
    );

    if (Marker != None)
        Marker.Initialize(Victim, InstigatedBy);
}


//=============================================================================
// SINGE TRACKING
//=============================================================================

function FireSinge(Pawn P, Pawn InstigatedBy)
{
    local BW_FuelPatch Patch;
    local int i;

    if (P == None)
        return;
		
	MarkDarkStarVictim(P, InstigatedBy);

    if (HasBurner(P, Patch))
    {
        Patch.AddFuel(0.5);
    }
    else
    {
        for (i = 0; i < SingeVictims.Length; i++)
        {
            if (SingeVictims[i].Vic == P)
            {
                SingeVictims[i].NextReduceTime = Level.TimeSeconds + 2.0;
                SingeVictims[i].Burns++;

                if (SingeVictims[i].Burns > 10)
                    MakeNewBurner(P, 5, InstigatedBy);

                return;
            }
        }

        SingeVictims.Length = i + 1;
        SingeVictims[i].NextReduceTime = Level.TimeSeconds + 2.0;
        SingeVictims[i].Vic = P;
        SingeVictims[i].Burns = 1;
    }
}


//=============================================================================
// DELAYED FLAME IMPACT
//=============================================================================

simulated function DoFlameHit(FlameHit Hit)
{
    local int i;
    local BW_FuelPatch Other;

    BurnRadius(4, 256, class'BW_WD002_KF.Weapon_RSDarkStar_DTBurned', 0, Hit.HitLoc, Hit.Instigator);

    if (NearFire(Hit.HitLoc, Other))
    {
        Other.AddFuel(0.5);
    }
    else
    {
        for (i = 0; i < SingeSpots.Length; i++)
        {
            if (VSize(SingeSpots[i].Loc - Hit.HitLoc) < 128)
            {
                SingeSpots[i].Hits++;

                if (SingeSpots[i].Hits > 3)
                {
                    MakeNewFire(
                        Hit.HitLoc + Hit.HitNorm * 32,
                        Hit.HitNorm,
                        Hit.Instigator,
                        Hit.HitActor
                    );

                    SingeSpots.Remove(i, 1);
                    return;
                }

                break;
            }
        }

        if (i >= SingeSpots.Length)
        {
            i = SingeSpots.Length;
            SingeSpots.Length = i + 1;

            SingeSpots[i].Loc = Hit.HitLoc;
            SingeSpots[i].Hits = 1;

            ClientSpawnScorch(Hit.HitLoc, Hit.HitNorm);
        }
    }
}

//=============================================================================
// CLIENT SCORCH IMPACT
//=============================================================================

simulated function ClientSpawnScorch(vector HitLoc, vector HitNorm)
{
    class'BW_WD002_KF.Weapon_RSDarkStar_IMScorch'.static.StartSpawn(HitLoc, HitNorm, 0, self);
}


//=============================================================================
// WALL IMPACT
//=============================================================================

function SprayWall(vector Loc, vector Norm, Pawn InstigatedBy, Actor HitActor)
{
    local BW_FuelPatch Other;

    if (NearFire(Loc, Other))
        Other.AddFuel(1);
    else
        MakeNewFire(Loc, Norm, InstigatedBy, HitActor);
}


//=============================================================================
// ACTOR SOAK
//=============================================================================

function SpraySoak(Actor Other, Pawn InstigatedBy, optional float FuelAmount)
{
    local BW_FuelPatch Patch;
    local vector Dummy;

    if (FuelAmount == 0)
        FuelAmount = 1;

    if (HasBurner(Other, Patch))
	{
		MarkDarkStarVictim(Pawn(Other), InstigatedBy);
		Patch.AddFuel(FuelAmount);
	}
	else if (Pawn(Other) != None &&
		(KFHumanPawn(Other) == None ||
		Level.Game.ReduceDamage(10, KFHumanPawn(Other), InstigatedBy, Other.Location, Dummy, class'Weapon_RSDarkStar_DTBurned') > 0))
	{
		MarkDarkStarVictim(Pawn(Other), InstigatedBy);
		MakeNewBurner(Other, 5, InstigatedBy);
	}
}


//=============================================================================
// REMOVE FIRE FROM ARRAYS
//=============================================================================

function PatchRemove(Emitter Other)
{
    local int i;

    for (i = 0; i < FlameNodes.Length; i++)
    {
        if (FlameNodes[i] == None)
        {
            FlameNodes.Remove(i, 1);
            i--;
            continue;
        }

        if (FlameNodes[i] == Other)
        {
            FlameNodes.Remove(i, 1);
            break;
        }
    }

    for (i = 0; i < GroundFires.Length; i++)
    {
        if (GroundFires[i] == None)
        {
            GroundFires.Remove(i, 1);
            i--;
            continue;
        }

        if (GroundFires[i] == Other)
        {
            GroundFires.Remove(i, 1);
            break;
        }
    }
}


//=============================================================================
// DELAYED HIT AND SINGE PROCESSING
//=============================================================================

event Tick(float DT)
{
    local int i;

    Super.Tick(DT);

    for (i = 0; i < FlameHits.Length; i++)
    {
        if (Level.TimeSeconds >= FlameHits[i].HitTime)
        {
            DoFlameHit(FlameHits[i]);
            FlameHits.Remove(i, 1);
            i--;
        }
    }

    for (i = 0; i < SingeVictims.Length; i++)
    {
        if (Level.TimeSeconds >= SingeVictims[i].NextReduceTime)
        {
            SingeVictims[i].Burns--;

            if (SingeVictims[i].Burns < 1)
            {
                SingeVictims.Remove(i, 1);
                i--;
            }
            else
                SingeVictims[i].NextReduceTime = Level.TimeSeconds + 0.25;
        }
    }
}


//=============================================================================
// RADIUS DAMAGE
//=============================================================================

simulated function BurnRadius(float DamageAmount, float DamageRadius, class<DamageType> DamageType, float Momentum, vector HitLocation, Pawn InstigatedBy, optional Actor Victim)
{
    local Actor Victims;
    local float DamageScale, Dist;
    local vector Dir, Dummy;

    if (bHurtEntry)
        return;

    bHurtEntry = true;

    foreach VisibleCollidingActors(class'Actor', Victims, DamageRadius, HitLocation)
    {
        if (Victims != self &&
            Victims.Role == ROLE_Authority &&
            !Victims.IsA('FluidSurfaceInfo') &&
            Victims != Victim)
        {
            Dir = Victims.Location - HitLocation;
            Dist = FMax(1, VSize(Dir));
            Dir = Dir / Dist;

            DamageScale = 1 - FMax(0, (Dist - Victims.CollisionRadius) / DamageRadius);

            if (KFHumanPawn(Victims) != None &&
                Level.Game.ReduceDamage(
                    DamageScale * DamageAmount,
                    KFHumanPawn(Victims),
                    InstigatedBy,
                    HitLocation,
                    Dummy,
                    DamageType
                ) <= 0)
                continue;

            if (Pawn(Victims) != None && FRand() - 0.4 < DamageScale)
                FireSinge(Pawn(Victims), InstigatedBy);

			if (Pawn(Victims) != None)
				MarkDarkStarVictim(Pawn(Victims), InstigatedBy);

            class'BallisticDamageType'.static.GenericHurt(Victims, DamageScale * DamageAmount, InstigatedBy, Victims.Location - 0.5 * (Victims.CollisionHeight + Victims.CollisionRadius) * Dir, DamageScale * Momentum * Dir, DamageType);
        }
    }

    bHurtEntry = false;
}


//=============================================================================
// FIRE LOOKUP
//=============================================================================

function bool HasBurner(Actor Other, out BW_FuelPatch Patch)
{
    local int i;
    local Weapon_RSDarkStar_ActorFire ActorBurn;

    for (i = 0; i < FlameNodes.Length; i++)
    {
        if (FlameNodes[i] == None)
            continue;

        ActorBurn = Weapon_RSDarkStar_ActorFire(FlameNodes[i]);

        if (ActorBurn != None &&
            (ActorBurn.Victim == Other || FlameNodes[i].Base == Other))
        {
            Patch = FlameNodes[i];
            return true;
        }
    }

    return false;
}


function bool NearFire(vector Loc, out BW_FuelPatch Other)
{
    local int i;

    for (i = 0; i < FlameNodes.Length; i++)
    {
        if (FlameNodes[i] != None &&
            VSize(FlameNodes[i].Location - Loc) < FlameNodes[i].Extent)
        {
            Other = FlameNodes[i];
            return true;
        }
    }

    return false;
}


//=============================================================================
// SPAWN SURFACE FIRE
//=============================================================================

function MakeNewFire(vector Loc, vector Norm, Pawn InstigatedBy, Actor HitActor)
{
    local Weapon_RSDarkStar_SurfaceFire NewFire;

    NewFire = Spawn(
        class'Weapon_RSDarkStar_SurfaceFire',
        InstigatedBy,
        ,
        Loc,
        Rotator(Norm)
    );

    if (NewFire == None)
        return;

    NewFire.GasControl = self;

    if (HitActor != None)
        NewFire.SetBase(HitActor);

    FlameNodes[FlameNodes.Length] = NewFire;
    GroundFires[GroundFires.Length] = NewFire;
}


//=============================================================================
// SPAWN ACTOR FIRE
//=============================================================================

function MakeNewBurner(Actor Other, int Fuel, Pawn InstigatedBy)
{
    local Weapon_RSDarkStar_ActorFire NewFire;

    if (Other == None)
        return;

    NewFire = Spawn(
        class'Weapon_RSDarkStar_ActorFire',
        InstigatedBy,
        ,
        Other.Location,
        Other.Rotation
    );

    if (NewFire == None)
        return;

    NewFire.GasControl = self;
	NewFire.SetFuel(Fuel);
	NewFire.Initialize(Other);

    FlameNodes[FlameNodes.Length] = NewFire;
}


//=============================================================================
// DEFAULT PROPERTIES
//=============================================================================

defaultproperties
{
    RemoteRole=ROLE_SimulatedProxy
    bNetNotify=True
}