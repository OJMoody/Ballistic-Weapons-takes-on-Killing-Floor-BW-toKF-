//=============================================================================
// DarkStar_Soul
//
// KF1 port of UT2K4 RSDarkSoul.
// Souls follow their killer, wander when they lose sight of them,
// and flee when damaged.
//
//=============================================================================

class DarkStar_Soul extends BallisticEmitter;

//=============================================================================
// MOVEMENT
//=============================================================================

var float Brakes;
var float MaxSpeed;

//=============================================================================
// COLLECTION
//=============================================================================

var() Sound CollectSound;

var Pawn Assailant;
var vector LassSeenLoc;
var Actor WanderTarget;
var Actor OldWanderTarget;

//=============================================================================
// DAMAGE RESPONSE
//=============================================================================

var vector TerrorLocation;
var Pawn TerrorInstigator;

//=============================================================================
// NETWORKING
//=============================================================================

var byte NetState;
var byte StateNum;

//=============================================================================
// SOUL VALUE
//=============================================================================

var float MySoulPower;
var float WanderCleanupTime;
var float WanderNextVisibilityCheck;


//=============================================================================
// REPLICATION
//=============================================================================

replication
{
    reliable if (Role == ROLE_Authority && bNetDirty)
        NetState, Assailant;

    unreliable if (Role == ROLE_Authority && bNetDirty)
        WanderTarget;
}


//=============================================================================
// NETWORK STATE UPDATE
//=============================================================================

simulated event PostNetReceive()
{
    if (NetState != StateNum)
    {
        switch (NetState)
        {
            case 0:
                GotoState('Spawning');
                break;

            case 1:
                GotoState('BackOff');
                break;

            case 2:
                GotoState('Follow');
                break;

            case 3:
                GotoState('Wander');
                break;

            case 4:
                GotoState('Terror');
                break;
        }
    }
}


//=============================================================================
// COLLECTION
//=============================================================================

event Touch(Actor Other)
{
    local Inventory Inv;
    local Pawn P;
    local BW_KFPlayerController BWPC;

    if (Role != ROLE_Authority)
        return;

    P = Pawn(Other);

    if (P == None || P != Assailant || !P.bCanPickupInventory)
        return;

    if (!FastTrace(Other.Location, Location))
        return;

    for (Inv = P.Inventory; Inv != None; Inv = Inv.Inventory)
    {
        if (Weapon_RSDarkStar_Main(Inv) != None)
        {
            BWPC = BW_KFPlayerController(P.Controller);

            if (BWPC == None)
                return;

            if (CollectSound != None)
                PlaySound(CollectSound, SLOT_Interact, 1.5);

            BWPC.AddDarkStarSoul();

            Destroy();
            return;
        }
    }
}


//=============================================================================
// WORLD COLLISION
//=============================================================================

simulated singular event HitWall(vector HitNormal, Actor Wall)
{
    local Vector VNorm;

    VNorm = (Velocity dot HitNormal) * HitNormal;
    Velocity = -VNorm * 0.5 + (Velocity - VNorm) * 0.9;
}


//=============================================================================
// PARTICLE MOVEMENT
//=============================================================================

simulated event Tick(float DT)
{
    local Vector V;

    if (VSize(Velocity) > MaxSpeed)
        Velocity = Normal(Velocity) * MaxSpeed;

    if (Acceleration == vect(0,0,0) && Brakes > 0)
    {
        Velocity = Normal(Velocity) *
            FMax(0, VSize(Velocity) - Brakes * DT);
    }

    if (Level.NetMode != NM_DedicatedServer)
    {
        if (Emitters.Length > 3 && Emitters[3] != None)
        {
            V = Velocity * 0.3;

            Emitters[3].StartVelocityRange.X.Min = V.X;
            Emitters[3].StartVelocityRange.X.Max = V.X;

            Emitters[3].StartVelocityRange.Y.Min = V.Y;
            Emitters[3].StartVelocityRange.Y.Max = V.Y;
        }
    }
}


//=============================================================================
// DAMAGE RESPONSE
//=============================================================================

event TakeDamage(
    int Damage,
    Pawn InstigatedBy,
    Vector HitLocation,
    Vector Momentum,
    class<DamageType> DamageType,
    optional int HitIndex
)
{
    if (HitLocation == Location)
    {
        if (Momentum != vect(0,0,0))
            TerrorLocation = Location - Momentum;
        else if (InstigatedBy != None)
            TerrorLocation = InstigatedBy.Location;
        else
            TerrorLocation = Location + VRand();
    }
    else
        TerrorLocation = HitLocation;

    TerrorInstigator = InstigatedBy;

    GotoState('Terror');
}


//=============================================================================
// SPAWNING
//=============================================================================

auto state Spawning
{
    event Touch(Actor Other);

    event TakeDamage(
		int Damage,
		Pawn InstigatedBy,
		Vector HitLocation,
		Vector Momentum,
		class<DamageType> DamageType,
		optional int HitIndex
	);

    simulated function BeginState()
    {
        NetState = 0;
        StateNum = 0;

        LassSeenLoc = Location;

        MaxSpeed = 200;
        Acceleration = vect(0,0,0);
        Velocity = vect(0,0,100) + VRand() * 50;

        Brakes = 250;

        SetTimer(0.5, false);
    }

    simulated event Timer()
    {
        SetCollisionSize(28, 28);
        GotoState('Follow');
    }
}


//=============================================================================
// BACK OFF
//=============================================================================

simulated state BackOff
{
    simulated function BeginState()
    {
        NetState = 1;
        StateNum = 1;

        MaxSpeed = 300;

        if (Assailant != None)
        {
            Acceleration = Normal(Location - Assailant.Location) * 80;
            Acceleration.Z *= 0.5;

            LassSeenLoc = Assailant.Location;
        }

        SetTimer(5, false);
    }

    simulated event Timer()
    {
        if (OwnerHasDarkStar())
        {
            if (VSize(Assailant.Location - Location) <= 2048 &&
                FastTrace(Assailant.Location, Location))
            {
                GotoState('Follow');
            }
            else
            {
                GotoState('Wander');
            }
        }
        else
        {
            Destroy();
        }
    }
}


//=============================================================================
// FOLLOW ASSAILANT
//=============================================================================

simulated state Follow
{
    simulated function BeginState()
    {
        NetState = 2;
        StateNum = 2;

        MaxSpeed = 250;

        SetTimer(0.1, true);
    }

    simulated event Timer()
    {
        if (Assailant == None)
        {
            GotoState('Wander');
            return;
        }

        if (!OwnerHasDarkStar())
        {
            GotoState('BackOff');
            return;
        }

        if (VSize(Assailant.Location - Location) > 2048 ||
            !FastTrace(Assailant.Location, Location))
        {
            GotoState('Wander');
            return;
        }

        LassSeenLoc = Assailant.Location;
        Acceleration = Normal(Assailant.Location - Location) * 50;
    }
}


//=============================================================================
// WANDER
//=============================================================================

simulated state Wander
{
    simulated function BeginState()
    {
        NetState = 3;
        StateNum = 3;

        MaxSpeed = 150;

        // Start a 30-second grace period.
        WanderCleanupTime = Level.TimeSeconds + 30.0;
        WanderNextVisibilityCheck = WanderCleanupTime;

        SetTimer(0.1, true);
    }

    simulated function FindDest()
    {
        local NavigationPoint N;
        local NavigationPoint Best;
        local float Dist;
        local float BestDist;

        if (WanderTarget != None)
            OldWanderTarget = WanderTarget;

        if (NavigationPoint(WanderTarget) != None)
        {
            N = NavigationPoint(WanderTarget);

            if (N.PathList.Length > 0)
                Best = N.PathList[Rand(N.PathList.Length)].End;

            if (Best != None)
            {
                WanderTarget = Best;
                return;
            }
        }

        BestDist = 999999;

        for (N = Level.NavigationPointList;
             N != None;
             N = N.NextNavigationPoint)
        {
            if (N == OldWanderTarget)
                continue;

            Dist = VSize(N.Location - Location);

            if (Dist < BestDist && FastTrace(N.Location, Location))
            {
                Best = N;
                BestDist = Dist;
            }
        }

        WanderTarget = Best;
    }

    simulated event Timer()
    {
        // Despawn check: authority only.
        if (Role == ROLE_Authority &&
            Level.TimeSeconds >= WanderCleanupTime &&
            Level.TimeSeconds >= WanderNextVisibilityCheck)
        {
            if (!PlayerCanSeeMe())
            {
                Kill();
                return;
            }

            // Still visible: check again in two seconds.
            WanderNextVisibilityCheck = Level.TimeSeconds + 2.0;
        }

        if (Assailant != None)
        {
            if (!OwnerHasDarkStar())
            {
                GotoState('BackOff');
                return;
            }

            if (VSize(Assailant.Location - Location) <= 2048 &&
                FastTrace(Assailant.Location, Location))
            {
                LassSeenLoc = Assailant.Location;
                GotoState('Follow');
                return;
            }
        }

        if (WanderTarget == None)
            FindDest();

        if (WanderTarget != None)
        {
            if (VSize(WanderTarget.Location - Location) < 100)
                FindDest();

            if (WanderTarget != None)
                Acceleration = Normal(WanderTarget.Location - Location) * 50;
        }
        else
        {
            Acceleration = VRand() * 50;
        }
    }
}


//=============================================================================
// FLEE FROM DAMAGE
//=============================================================================

simulated state Terror
{
    simulated function BeginState()
    {
        NetState = 4;
        StateNum = 4;

        MaxSpeed = 500;

        Acceleration = Normal(Location - TerrorLocation) * 250;

        SetTimer(5, false);
    }

    simulated event Timer()
    {
        if (Assailant == None)
            GotoState('Wander');
        else
            GotoState('Follow');
    }
}


//=============================================================================
// SPAWN SOUL
//=============================================================================

static function DarkStar_Soul SpawnSoul(
    vector StartLoc,
    Pawn Killer,
    Pawn Victim,
    Actor ControlActor)
{
    local DarkStar_Soul Soul;
    local vector HitLoc;
    local vector HitNorm;
    local vector SpawnLoc;
    local vector HitLoc2;
    local Actor T;

    if (ControlActor == None || Victim == None)
        return None;

    SpawnLoc = StartLoc;

    // Find the vertical midpoint of available space.
    T = ControlActor.Trace(
        HitLoc,
        HitNorm,
        StartLoc - vect(0,0,1) * 28,
        StartLoc,
        false,
        vect(16,16,0)
    );

    if (T == None)
        HitLoc = StartLoc - vect(0,0,1) * 28;

    T = ControlActor.Trace(
        HitLoc2,
        HitNorm,
        StartLoc + vect(0,0,1) * 28,
        StartLoc,
        false,
        vect(16,16,0)
    );

    if (T == None)
        HitLoc2 = StartLoc + vect(0,0,1) * 28;

    SpawnLoc.Z = HitLoc.Z + (HitLoc2.Z - HitLoc.Z) * 0.5;

    // Find the horizontal midpoint.
    T = ControlActor.Trace(
        HitLoc,
        HitNorm,
        StartLoc + vect(1,0,0) * 28,
        StartLoc,
        false,
        vect(0,16,16)
    );

    if (T == None)
        HitLoc = StartLoc + vect(1,0,0) * 28;

    T = ControlActor.Trace(
        HitLoc2,
        HitNorm,
        StartLoc - vect(1,0,0) * 28,
        StartLoc,
        false,
        vect(0,16,16)
    );

    if (T == None)
        HitLoc2 = StartLoc - vect(1,0,0) * 28;

    SpawnLoc.X = HitLoc.X + (HitLoc2.X - HitLoc.X) * 0.5;

    // Find the remaining horizontal midpoint.
    T = ControlActor.Trace(
        HitLoc,
        HitNorm,
        StartLoc + vect(0,1,0) * 28,
        StartLoc,
        false,
        vect(16,0,16)
    );

    if (T == None)
        HitLoc = StartLoc + vect(0,1,0) * 28;

    T = ControlActor.Trace(
        HitLoc2,
        HitNorm,
        StartLoc - vect(0,1,0) * 28,
        StartLoc,
        false,
        vect(16,0,16)
    );

    if (T == None)
        HitLoc2 = StartLoc - vect(0,1,0) * 28;

    SpawnLoc.Y = HitLoc.Y + (HitLoc2.Y - HitLoc.Y) * 0.5;

    Soul = ControlActor.Spawn(
		class'DarkStar_Soul',
		Victim,
		,
		SpawnLoc
	);

    if (Soul != None)
    {
        Soul.Assailant = Killer;

        if (KFMonster(Victim) != None)
            Soul.MySoulPower = Victim.HealthMax / 1000;
    }

    return Soul;
}


//=============================================================================
// OWNER WEAPON CHECK
//=============================================================================

simulated function bool OwnerHasDarkStar()
{
    local Inventory Inv;

    if (Assailant == None)
        return false;

    for (Inv = Assailant.Inventory; Inv != None; Inv = Inv.Inventory)
    {
        if (Weapon_RSDarkStar_Main(Inv) != None)
            return true;
    }

    return false;
}


//=============================================================================
// DEFAULT PROPERTIES
//=============================================================================

defaultproperties
{
    CollectSound=Sound'BWKF_WD002_RSDS_SN.RSDS.Dark-Soul'

    MySoulPower=1.0

    Begin Object Class=TrailEmitter Name=TrailEmitter2
        TrailShadeType=PTTST_Linear
        TrailLocation=PTTL_FollowEmitter
        MaxPointsPerTrail=350
        DistanceThreshold=50.0
        PointLifeTime=1.0
        MaxParticles=1
        StartSizeRange=(X=(Min=25.0,Max=30.0))
        DrawStyle=PTDS_Darken
        Texture=Texture'BWKF_WD002_RSDS_T.DarkStar.DarkTrail'
        SecondsBeforeInactive=0.0
        LifetimeRange=(Min=999999.0,Max=999999.0)
    End Object
    Emitters(0)=TrailEmitter'DarkStar_Soul.TrailEmitter2'

    Begin Object Class=SpriteEmitter Name=SpriteEmitter3
        FadeOut=True
        FadeIn=True
        SpinParticles=True
        UniformSize=True
        ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
        ColorScale(1)=(RelativeTime=1.0,Color=(B=255,G=255,R=255,A=255))
        FadeOutStartTime=0.7
        FadeInEndTime=0.37
        CoordinateSystem=PTCS_Relative
        MaxParticles=2
        SpinsPerSecondRange=(X=(Max=0.1))
        StartSpinRange=(X=(Max=1.0))
        StartSizeRange=(X=(Min=75.0,Max=75.0),Y=(Min=75.0,Max=75.0),Z=(Min=75.0,Max=75.0))
        DrawStyle=PTDS_Darken
        Texture=Texture'BWKF_Core_T.Particles.FlareB1'
        SecondsBeforeInactive=0.0
        LifetimeRange=(Min=1.0,Max=1.0)
    End Object
    Emitters(1)=SpriteEmitter'DarkStar_Soul.SpriteEmitter3'

    Begin Object Class=SpriteEmitter Name=SpriteEmitter4
        FadeOut=True
        FadeIn=True
        SpinParticles=True
        UniformSize=True
        ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
        ColorScale(1)=(RelativeTime=1.0,Color=(B=255,G=255,R=255,A=255))
        ColorMultiplierRange=(Y=(Min=0.5,Max=0.5),Z=(Min=0.0,Max=0.0))
        FadeOutStartTime=0.72
        FadeInEndTime=0.69
        CoordinateSystem=PTCS_Relative
        MaxParticles=2
        SpinsPerSecondRange=(X=(Max=0.025))
        StartSpinRange=(X=(Min=0.5,Max=0.5))
        StartSizeRange=(X=(Min=48.0,Max=50.0),Y=(Min=48.0,Max=50.0),Z=(Min=48.0,Max=50.0))
        Texture=Texture'BWKF_WD002_RSDS_T.DarkStar.EvilSoul'
        SecondsBeforeInactive=0.0
        LifetimeRange=(Min=1.5,Max=1.5)
    End Object
    Emitters(2)=SpriteEmitter'DarkStar_Soul.SpriteEmitter4'

    Begin Object Class=SpriteEmitter Name=SpriteEmitter5
        UseColorScale=True
        FadeOut=True
        SpinParticles=True
        UseSizeScale=True
        UseRegularSizeScale=False
        UniformSize=True
        ColorScale(0)=(Color=(A=255))
        ColorScale(1)=(RelativeTime=0.346429,Color=(G=128,R=255,A=255))
        ColorScale(2)=(RelativeTime=1.0,Color=(R=255,A=255))
        ColorMultiplierRange=(X=(Min=0.5,Max=0.5),Y=(Min=0.5,Max=0.5),Z=(Min=0.5,Max=0.5))
        FadeOutStartTime=0.28
        MaxParticles=50
        StartSpinRange=(X=(Min=0.5,Max=0.5))
        SizeScale(0)=(RelativeSize=1.1)
        SizeScale(1)=(RelativeTime=0.31,RelativeSize=0.5)
        SizeScale(2)=(RelativeTime=1.0)
        StartSizeRange=(X=(Min=25.0,Max=25.0),Y=(Min=25.0,Max=25.0),Z=(Min=25.0,Max=25.0))
        Texture=Texture'BWKF_Core_T.Particles.AquaFlareA1'
        SecondsBeforeInactive=0.0
        LifetimeRange=(Min=0.5,Max=0.5)
        StartVelocityRange=(X=(Min=-100.0,Max=-100.0),Z=(Min=-300.0,Max=-300.0))
    End Object
    Emitters(3)=SpriteEmitter'DarkStar_Soul.SpriteEmitter5'

    AutoDestroy=True
    bUpdateSimulatedPosition=True
    bOnlyDirtyReplication=True
    bIgnoreVehicles=True
    Physics=PHYS_Flying
    RemoteRole=ROLE_SimulatedProxy
    NetUpdateFrequency=10.0
    bCanBeDamaged=True
    CollisionRadius=16.0
    CollisionHeight=16.0
    bCollideActors=True
    bCollideWorld=True
    bUseCylinderCollision=True
    bNetNotify=True
    bNotOnDedServer=False
}