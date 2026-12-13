//=============================================================================
// Weapon_RSDarkStar_FlameProjectile
//
// Travelling flame projectile.
// KF1 port based on RSDarkStar_Projectile.
//=============================================================================

class Weapon_RSDarkStar_FlameProjectile extends BallisticProjectile;

var Weapon_RSDarkStar_FlameControl FireControl;
var vector EndPoint;
var vector StartPoint;
var array<Actor> AlreadyHit;


//=============================================================================
// INITIALIZATION
//=============================================================================

simulated event PreBeginPlay()
{
    if (Owner != None && Pawn(Owner) != None)
        Instigator = Pawn(Owner);

    Super.PreBeginPlay();
}


function InitFlame(vector End)
{
    EndPoint = End;
    StartPoint = Location;
}


//=============================================================================
// MOVEMENT
//=============================================================================

event Tick(float DT)
{
    Super.Tick(DT);

    if (Vector(Rotation) Dot Normal(EndPoint - Location) < 0.0)
        Destroy();
}


//=============================================================================
// DELAYED PROJECTILE START
//=============================================================================

simulated function Timer()
{
    if (StartDelay > 0)
    {
        SetCollision(true, false, false);
        StartDelay = 0;
        SetPhysics(default.Physics);
        bDynamicLight = default.bDynamicLight;
        bHidden = default.bHidden;
        InitProjectile();
    }
    else
        Super.Timer();
}


//=============================================================================
// DIRECT IMPACT
//=============================================================================

simulated function ProcessTouch(Actor Other, vector HitLocation)
{
    local int i;
    local KFMonster KFM;

    if (Other == None ||
        (!bCanHitOwner &&
        (Other == Instigator || Other == Owner || Other.Base == Instigator)))
        return;

    if (Other.IsA('ExtendedZCollision'))
    {
        KFM = KFMonster(Other.Owner);

        if (KFM != None && Level.TimeSeconds <= KFM.SpawnTime + 0.1)
            return;
    }

    if (KFBulletWhipAttachment(Other) != None)
        return;

    if (KFHumanPawn(Other) != None &&
        Instigator != None &&
        KFHumanPawn(Other).PlayerReplicationInfo.Team.TeamIndex ==
        Instigator.PlayerReplicationInfo.Team.TeamIndex)
        return;

    for (i = 0; i < AlreadyHit.Length; i++)
    {
        if (AlreadyHit[i] == Other)
            return;
    }

    if (Role == ROLE_Authority)
        DoDamage(Other, HitLocation);

    if (CanPenetrate(Other) && Other != HitActor)
    {
        AlreadyHit[AlreadyHit.Length] = Other;
        HitActor = Other;
    }
    else
        Destroy();

    if (Pawn(Other) != None && FireControl != None)
        FireControl.FireSinge(Pawn(Other), Instigator);
}


//=============================================================================
// DEFAULT PROPERTIES
//=============================================================================

defaultproperties
{
    bPenetrate=True
    StartDelay=0.050000

    Speed=3000.000000

    Damage=8.000000
    MyDamageType=Class'BW_WD001_KF.Weapon_RX22AFlamer_DTBurned'

	bHidden=True
    RemoteRole=ROLE_None
    LifeSpan=0.600000

    CollisionRadius=32.000000
    CollisionHeight=32.000000

    bCollideActors=False
    bCollideWorld=False
    bBlockZeroExtentTraces=False
    bBlockNonZeroExtentTraces=False
}