class Weapon_RSDarkStar_ProjectileFireBomb extends BallisticProjectile;

//=============================================================================
// MOVEMENT
//=============================================================================

simulated event Tick(float DT)
{
    local Rotator R;

    // Accelerate until maximum speed is reached.
    if (Speed < MaxSpeed)
    {
        Speed = FMin(MaxSpeed, Speed + 16000 * DT);
        Velocity = Normal(Velocity) * Speed;

        if (Speed >= MaxSpeed)
            SetPhysics(PHYS_Falling);
    }

    // Face the direction of travel while retaining projectile roll.
    R.Roll = Rotation.Roll;
    SetRotation(Rotator(Velocity) + R);
}

//=============================================================================
// EFFECTS
//=============================================================================

simulated function InitEffects()
{
    Super.InitEffects();

    if (Emitter(Trail) != None)
        class'BallisticEmitter'.static.ScaleEmitter(Emitter(Trail), DrawScale / 2);
}

//=============================================================================
// LANDING
//=============================================================================

simulated event Landed(Vector HitNormal)
{
    HitWall(HitNormal, Level);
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

    for (i = 0; i < Victim.Attached.Length; i++)
    {
        Burner = Weapon_RSDarkStar_Burner(Victim.Attached[i]);

        if (Burner != None)
        {
            Burner.Refresh();
            return;
        }
    }

    Burner = Spawn(
        Class'BW_WD002_KF.Weapon_RSDarkStar_Burner',
        Victim,
        ,
        Victim.Location
    );

    if (Burner != None)
        Burner.Initialize(Victim);
}

//=============================================================================
// DIRECT DAMAGE
//=============================================================================

simulated function DoDamage(Actor Other, Vector HitLocation)
{
    local class<DamageType> DT;
    local float Dmg;
    local Actor Victim;

    if (Other == None)
        return;

    if (Instigator == None || Instigator.Controller == None)
        Other.SetDelayedDamageInstigatorController(InstigatorController);

    Victim = GetDamageVictim(
        Other,
        HitLocation,
        Normal(Velocity),
        Dmg,
        DT
    );

    // Apply the visual only to the direct-hit victim.
    if (Role == ROLE_Authority)
        ApplyDarkStarBurner(Victim);

    class'BallisticDamageType'.static.GenericHurt(
        Victim,
        Dmg,
        Instigator,
        HitLocation,
        MomentumTransfer * Normal(Velocity),
        DT
    );
}

//=============================================================================
// WALL IMPACT
//=============================================================================

simulated singular function HitWall(Vector HitNormal, Actor Wall)
{
    if (Role == ROLE_Authority)
    {
        if (!Wall.bStatic && !Wall.bWorldGeometry)
        {
            DoDamage(Wall, Location);
            HurtWall = Wall;
        }

        MakeNoise(1.0);
    }

    Explode(Location + ExploWallOut * HitNormal, HitNormal);

    HurtWall = None;
}

//=============================================================================
// RADIUS DAMAGE
//=============================================================================

simulated function TargetedHurtRadius(
    float DamageAmount,
    float DamageRadius,
    class<DamageType> DamageType,
    float Momentum,
    Vector HitLocation,
    optional Actor Victim
)
{
    local Actor Victims;
    local float DamageScale;
    local float Dist;
    local Vector Dir;

    if (bHurtEntry)
        return;

    bHurtEntry = True;

    foreach VisibleCollidingActors(class'Actor', Victims, DamageRadius, HitLocation)
    {
        if (Victims != Self &&
			Victims.Role == ROLE_Authority &&
			!Victims.IsA('FluidSurfaceInfo') &&
			Victims != Victim &&
			Victims != HurtWall)
        {
            Dir = Victims.Location - HitLocation;
            Dist = FMax(1, VSize(Dir));
            Dir = Dir / Dist;

            DamageScale = 1 - FMax(
                0,
                (Dist - Victims.CollisionRadius) / DamageRadius
            );

            if (Instigator == None || Instigator.Controller == None)
				Victims.SetDelayedDamageInstigatorController(InstigatorController);

			// Apply Dark Star visual to Zeds caught in the explosion.
			if (Pawn(Victims) != None)
				ApplyDarkStarBurner(Victims);


            class'BallisticDamageType'.static.GenericHurt(
                Victims,
                DamageScale * DamageAmount,
                Instigator,
                Victims.Location - 0.5 * (Victims.CollisionHeight + Victims.CollisionRadius) * Dir,
                DamageScale * Momentum * Dir,
                DamageType
            );
        }
    }

    bHurtEntry = False;
}

//=============================================================================
// EXPLOSION
//=============================================================================

simulated function Explode(Vector HitLocation, Vector HitNormal)
{
    local int Surf;
    local Actor Wall;

    if (bDeleteMe || bExploded)
        return;

    if (ShakeRadius > 0)
        ShakeView(HitLocation);

    if (bCheckHitSurface)
    {
        CheckSurface(HitLocation, HitNormal, Surf, Wall);

        if (ImpactManager != None && Level.NetMode != NM_DedicatedServer)
            ImpactManager.static.StartSpawn(HitLocation, HitNormal, Surf, Self);
    }

    BlowUp(HitLocation);

    bExploded = True;
    Destroy();
}

//=============================================================================
// RADIUS DAMAGE
//=============================================================================

simulated function BlowUp(Vector HitLocation)
{
    if (Role != ROLE_Authority)
        return;

    if (DamageRadius > 0)
    {
        TargetedHurtRadius(
            Damage,
            DamageRadius,
            MyRadiusDamageType,
            MomentumTransfer,
            HitLocation
        );
    }

    MakeNoise(1.0);
}

//=============================================================================
// DEFAULT PROPERTIES
//=============================================================================

defaultproperties
{
    ImpactManager=Class'BW_WD002_KF.Weapon_RSDarkStar_IMFireBomb'
    PenetrateManager=Class'BW_WD002_KF.Weapon_RSDarkStar_IMFireBomb'

    bRandomStartRotaion=False
    TrailClass=Class'BW_WD002_KF.Weapon_RSDarkStar_TrailEmitterFireBomb'

    MyDamageType=Class'BW_WD002_KF.Weapon_RSDarkStar_DamageType'
	MyRadiusDamageType=Class'BW_WD002_KF.Weapon_RSDarkStar_DamageType'

    bTearOnExplode=False
    bCheckHitSurface=True

    ShakeRadius=384.000000
    ShakeRotMag=(Y=200.000000,Z=128.000000)
    ShakeRotRate=(X=3000.000000,Z=3000.000000)
    ShakeRotTime=2.000000
    ShakeOffsetMag=(Y=15.000000,Z=15.000000)
    ShakeOffsetTime=2.000000

    Speed=4000.000000
    MaxSpeed=4000.000000

    bSwitchToZeroCollision=True

    Damage=150.000000
    DamageRadius=256.000000
    MomentumTransfer=80000.000000

    LightType=LT_Steady
    LightEffect=LE_QuadraticNonIncidence
    LightBrightness=160.000000
    LightRadius=12.000000
    DrawType=DT_None
    bDynamicLight=True

    bNetTemporary=False
    bSkipActorPropertyReplication=True
    bOnlyDirtyReplication=True

    Physics=PHYS_Falling

    AmbientSound=Sound'BWKF_WD002_RSDS_SN.RSDS.Dark-Fire1FlyBy'

    LifeSpan=16.000000
    DrawScale=1.500000

    SoundVolume=255
    SoundRadius=75.000000

    CollisionRadius=8.000000
    CollisionHeight=8.000000

    bProjTarget=True
    bCollideActors=True
    bCollideWorld=True
}