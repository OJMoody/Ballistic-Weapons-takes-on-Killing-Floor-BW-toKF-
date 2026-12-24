//=============================================================================
// Weapon_RSDarkStar_ProjectileFast
//
// KF1 conversion of the original RSDarkFastProjectile.
// Soul spawning, Nova Staff interactions and UT2004-specific
// functionality removed.
//=============================================================================

class Weapon_RSDarkStar_ProjectileFast extends BallisticProjectile;
var int ImpactEffectIndex;

//=============================================================================
// VARIABLES
//=============================================================================

var float DamageGainStartTime;
var float DamageGainEndTime;
var float MaxDamageGainFactor;


//-----------------------------------------------------------------------------
// PostBeginPlay
//-----------------------------------------------------------------------------

simulated function PostBeginPlay()
{
    Super.PostBeginPlay();
}


//-----------------------------------------------------------------------------
// Damage scaling
//
// Original projectile damage gain:
// - Starts increasing after 0.05 seconds.
// - Reaches maximum damage at 0.2 seconds.
// - Maximum damage multiplier is 1.5.
//
// Base Damage and DamageRadius are never modified.
//-----------------------------------------------------------------------------

simulated function float GetAgeDamageScale()
{
    local float ProjectileAge;
    local float DamageProgress;

    ProjectileAge = Default.LifeSpan - LifeSpan;

    if (ProjectileAge <= DamageGainStartTime)
        return 1.0;

    if (ProjectileAge >= DamageGainEndTime)
        return 1.0 + MaxDamageGainFactor;

    DamageProgress =
        (ProjectileAge - DamageGainStartTime) /
        (DamageGainEndTime - DamageGainStartTime);

    return 1.0 + (MaxDamageGainFactor * DamageProgress);
}


//-----------------------------------------------------------------------------
// Direct impact
//-----------------------------------------------------------------------------

simulated function ProcessTouch(Actor Other, Vector HitLocation)
{
    local Vector X;

    if (Other == None)
        return;

    // Allow the projectile to pass through its owner and attached actors.
    if
    (
        !bCanHitOwner &&
        (
            Other == Instigator ||
            Other.Base == Instigator ||
            Other == Owner
        )
    )
    {
        X = Normal(Velocity);

        SetLocation
        (
            Location +
            X *
            (
                Other.CollisionHeight * 2 * Abs(X.Z) +
                Other.CollisionRadius * 2 * (1 - Abs(X.Z))
            ) *
            1.2
        );

        return;
    }

    if (Role == ROLE_Authority)
    {
        if (Instigator == None || Instigator.Controller == None)
            Other.SetDelayedDamageInstigatorController(InstigatorController);

        Other.TakeDamage(
            Damage * GetAgeDamageScale(),
            Instigator,
            HitLocation,
            MomentumTransfer * Normal(Velocity),
            MyDamageType
        );

        // Fast Bolts use effect 4 against Zeds.
        if (Pawn(Other) != None)
            ImpactEffectIndex = 4;
        else
            ImpactEffectIndex = 3;

        Explode(HitLocation, Normal(HitLocation - Other.Location));
    }
}

//-----------------------------------------------------------------------------
// Wall impact
//-----------------------------------------------------------------------------

simulated singular function HitWall(Vector HitNormal, Actor Wall)
{
    if (Role == ROLE_Authority)
    {
        if (!Wall.bStatic && !Wall.bWorldGeometry)
        {
            if (Instigator == None || Instigator.Controller == None)
                Wall.SetDelayedDamageInstigatorController(InstigatorController);

            Wall.TakeDamage(
                Damage * GetAgeDamageScale(),
                Instigator,
                Location,
                MomentumTransfer * Normal(Velocity),
                MyDamageType
            );

            HurtWall = Wall;
        }

        MakeNoise(1.0);
    }

    Explode(Location + ExploWallOut * HitNormal, HitNormal);

    HurtWall = None;
}


//-----------------------------------------------------------------------------
// Explosion damage
//-----------------------------------------------------------------------------

simulated function BlowUp(Vector HitLocation)
{
    if (Role == ROLE_Authority)
    {
        TargetedHurtRadius(
            Damage * GetAgeDamageScale(),
            DamageRadius * GetAgeDamageScale(),
            MyDamageType,
            MomentumTransfer,
            HitLocation
        );

        MakeNoise(1.0);
    }
}


//-----------------------------------------------------------------------------
// Explosion
//-----------------------------------------------------------------------------

simulated function Explode(Vector HitLocation, Vector HitNormal)
{
    if (bDeleteMe || bExploded)
        return;

    // Spawn the correct Fast impact effect.
    if (ImpactManager != None && Level.NetMode != NM_DedicatedServer)
    {
        if (Instigator != None)
            ImpactManager.static.StartSpawn(HitLocation, HitNormal, ImpactEffectIndex, Instigator);
        else
            ImpactManager.static.StartSpawn(HitLocation, HitNormal, ImpactEffectIndex, Level.GetLocalPlayerController());
    }

    if (ImpactSound != None)
        PlaySound(ImpactSound, SLOT_Misc);

    BlowUp(HitLocation);

    bExploded = True;
    Destroy();
}


//=============================================================================
// DEFAULT PROPERTIES
//=============================================================================

defaultproperties
{
    Damage=40.000000
    DamageRadius=0.000000
    Speed=4000.000000
    MaxSpeed=10000.000000
    DamageGainStartTime=0.050000
    DamageGainEndTime=0.200000
    MaxDamageGainFactor=0.500000
    StaticMesh=StaticMesh'BWKF_WD002_RSDS_SM.Effects.DarkProjSmall'
    ImpactManager=Class'BW_WD002_KF.Weapon_RSDarkStar_IMProjectileSlow'
    bCheckHitSurface=True
	MyDamageType=Class'BW_WD002_KF.Weapon_RSDarkStar_DamageTypeFast'
    TrailClass=Class'BW_WD002_KF.Weapon_RSDarkStar_TrailEmitterFast'

    bUsePositionalDamage=True
	ImpactEffectIndex=3

    LightType=LT_Steady
    LightEffect=LE_NonIncidence
    LightBrightness=128.000000
    LightRadius=7.000000
    bDynamicLight=True

    bTrueBallistics=False

    AmbientSound=Sound'BWKF_WD002_RSDS_SN.RSDS.Dark-Fire1FlyBy'

    LifeSpan=1.000000

    DrawScale=2.000000

    SoundVolume=255
    SoundRadius=75.000000

    CollisionRadius=1.000000
    CollisionHeight=1.000000

    bCollideActors=True
    bCollideWorld=True

    bProjTarget=True
    bNetTemporary=False
    bSkipActorPropertyReplication=True
    bOnlyDirtyReplication=True
    bSwitchToZeroCollision=True

    bFixedRotationDir=True
    RotationRate=(Roll=100000)

    MomentumTransfer=100.000000
}