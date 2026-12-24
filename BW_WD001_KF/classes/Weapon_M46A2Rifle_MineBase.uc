class Weapon_M46A2Rifle_MineBase extends BallisticProjectile
    abstract;

var() Sound DetonateSound;
var float TriggerStartTime;
var() Sound AttachSound;

var bool bDetonationEffectsPlayed;

simulated function bool IsStationary()
{
    return True;
}

simulated function ProcessTouch(Actor Other, Vector HitLocation)
{
    // Placed mines must not detonate from physical contact.
    // Gun damage is handled separately through TakeDamage().
    return;
}

event TakeDamage(int Damage,Pawn EventInstigator,vector HitLocation,vector Momentum,class<DamageType> DamageType,optional int HitIndex)
{
    local Weapon_M46A2Rifle_ProximityMine ProximityMine;
    local Weapon_M46A2Rifle_StickyMine StickyMine;

    if (Role != ROLE_Authority || bDeleteMe || Damage <= 0)
        return;

    ProximityMine = Weapon_M46A2Rifle_ProximityMine(Self);

    if (ProximityMine != None)
    {
        if (ProximityMine.bDetonated)
            return;

        ProximityMine.bDetonated = True;
        ProximityMine.DetonateMine();
        return;
    }

    StickyMine = Weapon_M46A2Rifle_StickyMine(Self);

    if (StickyMine != None)
    {
        if (StickyMine.bDetonated)
            return;

        if (DetonateSound != None)
            PlaySound(DetonateSound,, 2.0,, 256.0);

        StickyMine.DetonateStickyMine();
        return;
    }

    Destroy();
}

simulated function SpawnMineDetonationEffects()
{
    if (bDetonationEffectsPlayed || Level.NetMode == NM_DedicatedServer)
        return;

    bDetonationEffectsPlayed = True;

    if (ImpactManager != None)
        ImpactManager.static.StartSpawn(Location, TearOffHitNormal, 0, self);
}

function FinishMineDetonation()
{
    if (Role != ROLE_Authority)
        return;

    TearOffHitNormal = Vector(Rotation);

    // Play effects locally on standalone and listen servers.
    SpawnMineDetonationEffects();

    // Notify remote clients.
    bTearOff = True;
    GoToState('NetTrapped');
}

simulated event TornOff()
{
    // Play effects on clients receiving the tear-off notification.
    SpawnMineDetonationEffects();
}

defaultproperties
{
    StaticMesh=StaticMesh'BWKF_WD001_M46_SM.pickups.M46_GrenadeProj_Main'
    DetonateSound=Sound'BWKF_WD001_M46_SN.M46.OA-AR_GrenadeBeep'
	ImpactManager=Class'BW_WD001_KF.Weapon_M46A2Rifle_ImpactManager'
	AttachSound=Sound'BWKF_WD001_M46_SN.M46.OA-AR_GrenadeImpact'

    MyRadiusDamageType=None
    MyDamageType=None

    ShakeRadius=512.000000
    MotionBlurRadius=384.000000
    MotionBlurFactor=3.000000
    MotionBlurTime=4.000000

    CullDistance=2500.000000
    bNetTemporary=False
    Physics=PHYS_None
    LifeSpan=0.000000
    DrawScale=0.450000
    bUnlit=False

    CollisionRadius=16.000000
    CollisionHeight=16.000000
    bCollideWorld=False
	bBlockActors=False
	bBlockPlayers=False
    bProjTarget=True
    bNetNotify=True
}