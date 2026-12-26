class Weapon_HAMR_Beacon extends Weapon_HAMR_Projectile;


//=============================================================================
// BEACON REGISTRATION
//=============================================================================

simulated function PostNetBeginPlay()
{
    local Weapon_HAMR_Main HAMR;

    Super.PostNetBeginPlay();

    if (Level.NetMode == NM_DedicatedServer)
        return;

    HAMR = Weapon_HAMR_Main(Owner);

    if (HAMR != None)
    {
        HAMR.AddBeacon(
            self,
            Location,
            Rotation,
            Weapon_HAMR_BeaconTrail(Trail)
        );
    }
}


//=============================================================================
// IMPACT
//=============================================================================

simulated function ProcessTouch(Actor Other, Vector HitLocation)
{
    // Beacon passes through actors without damage.
}

simulated function HitWall(Vector HitNormal, Actor Wall)
{
    Explode(Location, HitNormal);
}

simulated function Explode(Vector HitLocation, Vector HitNormal)
{
    local Weapon_HAMR_Main HAMR;
    local Weapon_HAMR_ExplodeSphere Sphere;

    if (Role != ROLE_Authority || bExploded)
        return;

    bExploded = True;

    HAMR = Weapon_HAMR_Main(Owner);

    if (HAMR != None)
    {
        Sphere = Spawn(
            Class'BW_WD004_KF.Weapon_HAMR_ExplodeSphere',
            HAMR,
            ,
            HitLocation
        );

        HAMR.BeaconHit(self, HitLocation, Sphere);
    }

    Destroy();
}


//=============================================================================
// DEFAULT PROPERTIES
//=============================================================================

defaultproperties
{
    TrailClass=Class'BW_WD004_KF.Weapon_HAMR_BeaconTrail'
	FlySound=None
	StaticMesh=None

    Damage=0.000000
    DamageRadius=0.000000
    MomentumTransfer=0.000000

    ImpactManager=None
    MyDamageType=None
    MyRadiusDamageType=None

    bCanBeDamaged=False
    bDisturbFluidSurface=False
}