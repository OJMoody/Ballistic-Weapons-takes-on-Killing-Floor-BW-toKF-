//=============================================================================
// Weapon_RSDarkStar_ProjectileSlow
//
// KF1 conversion of the original RSDarkProjectile.
// Soul spawning and UT2004-specific interactions removed.
//=============================================================================

class Weapon_RSDarkStar_ProjectileSlow extends BallisticProjectile;

var float ScaleTime;
var int ImpactEffectIndex;

//-----------------------------------------------------------------------------
// PostBeginPlay
//-----------------------------------------------------------------------------

simulated function PostBeginPlay()
{
    Super.PostBeginPlay();

    ScaleTime = Level.TimeSeconds + 0.6;
}

//-----------------------------------------------------------------------------
// Projectile scale animation
// Original source shrinks the projectile along its X axis.
//-----------------------------------------------------------------------------

simulated function Tick(float DT)
{
    local vector DS;

    DS = Default.DrawScale3D;

    DS.X = (ScaleTime - Level.TimeSeconds) / 0.6;

    if (DS.X <= 0.0)
    {
        DS.X = 0.0;
        SetDrawScale3D(DS);
        Disable('Tick');
        return;
    }

    if (DS.X >= 1.0)
    {
        DS.X = 1.0;
        Disable('Tick');
    }

    SetDrawScale3D(DS);
}

//-----------------------------------------------------------------------------
// Damage scaling
// Maximum damage and radius multiplier: 1.6.
// Base Damage and DamageRadius are never modified.
//-----------------------------------------------------------------------------

simulated function float GetAgeDamageScale()
{
    local float ProjectileAge;

    ProjectileAge = Default.LifeSpan - LifeSpan;

    return 1.0 + (0.6 * FMin(ProjectileAge, 1.0));
}

//=============================================================================
// DARK STAR BURN VISUAL
//=============================================================================

simulated function ApplyDarkStarBurner(Actor Victim)
{
    local int i;
    local Weapon_RSDarkStar_Burner Burner;

    if (Role != ROLE_Authority || Pawn(Victim) == None)
        return;

    // Look for an existing Dark Star burner attached to the victim.
    for (i = 0; i < Victim.Attached.Length; i++)
    {
        Burner = Weapon_RSDarkStar_Burner(Victim.Attached[i]);

        if (Burner != None)
        {
            Burner.Refresh();
            return;
        }
    }

    // No existing burner: spawn a new visual actor.
    Burner = Spawn(
        Class'BW_WD002_KF.Weapon_RSDarkStar_Burner',
        Victim,
        ,
        Victim.Location
    );

    if (Burner != None)
        Burner.Initialize(Victim);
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

        ApplyDarkStarBurner(Other);

        Other.TakeDamage(
            Damage * GetAgeDamageScale(),
            Instigator,
            HitLocation,
            MomentumTransfer * Normal(Velocity),
            MyDamageType
        );

        // Select the correct Zed impact effect.
        if (Pawn(Other) != None)
        {
            if (Pawn(Other).Health <= 0)
                ImpactEffectIndex = 2;
            else
                ImpactEffectIndex = 1;
        }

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

	ImpactEffectIndex = 0;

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
            MyRadiusDamageType,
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

    // Spawn the correct Slow impact effect.
    if (ImpactManager != None && Level.NetMode != NM_DedicatedServer)
    {
        ImpactManager.static.StartSpawn(
            HitLocation,
            HitNormal,
            ImpactEffectIndex,
            self
        );
    }

    if (ImpactSound != None)
        PlaySound(ImpactSound, SLOT_Misc);

    BlowUp(HitLocation);

    bExploded = True;

    Destroy();
}

//=============================================================================

defaultproperties
{
    Damage=100.000000
    DamageRadius=128.000000
	Speed=5000.000000
	MaxSpeed=14000.000000
	StaticMesh=StaticMesh'BWKF_WD002_RSDS_SM.Effects.DarkProjBig'
	ImpactManager=Class'BW_WD002_KF.Weapon_RSDarkStar_IMProjectileSlow'
	bCheckHitSurface=True
	TrailClass=Class'BW_WD002_KF.Weapon_RSDarkStar_TrailEmitterSlow'
	MyDamageType=Class'BW_WD002_KF.Weapon_RSDarkStar_DamageType'
	MyRadiusDamageType=Class'BW_WD002_KF.Weapon_RSDarkStar_RadiusDamageType'
	bUsePositionalDamage=True
	
	LightType=LT_Steady
	LightEffect=LE_QuadraticNonIncidence
	LightBrightness=160.000000
	LightRadius=12.000000
	bDynamicLight=True
	bTrueBallistics=False
	ImpactEffectIndex=0
	
	AmbientSound=Sound'BWKF_WD002_RSDS_SN.RSDS.Dark-Fire1FlyBy'
	
	LifeSpan=4.000000
	
	DrawScale3D=(X=1.500000,Y=1.000000,Z=1.000000)
    DrawScale=2.000000
	
	SoundRadius=75
    SoundVolume=255
	
	RotationRate=(Roll=16384)
	
    CollisionHeight=1.000000
    CollisionRadius=1.000000
	bCollideActors=True
    bCollideWorld=True
    MomentumTransfer=10000.000000
    bNetTemporary=False
    bOnlyDirtyReplication=True
    bProjTarget=True
    bSkipActorPropertyReplication=True
    bSwitchToZeroCollision=True    
}