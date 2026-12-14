class Weapon_RSDarkStar_ImmolatingAura extends Actor;

//=============================================================================
// CONFIGURATION
//=============================================================================

var() float AuraRadius;
var() int AuraDamage;
var() float DamageInterval;

var Pawn AuraOwner;
var Weapon_RSDarkStar_IERampage RampageEffect;


//=============================================================================
// INITIALIZATION
//=============================================================================

function PostBeginPlay()
{
    Super.PostBeginPlay();

    if (Role != ROLE_Authority)
        return;

    AuraOwner = Pawn(Owner);
	
	RampageEffect = Spawn(class'BW_WD002_KF.Weapon_RSDarkStar_IERampage', AuraOwner, , AuraOwner.Location - vect(0,0,1) * AuraOwner.CollisionHeight, AuraOwner.Rotation + rot(16384,0,0));

if (RampageEffect != None)
    RampageEffect.SetBase(AuraOwner);

    if (AuraOwner == None)
    {
        Destroy();
        return;
    }

    SetTimer(DamageInterval, true);
}


//=============================================================================
// IGNITE ZED
//=============================================================================

function IgniteZed(KFMonster Zed)
{
    local int i;
    local Weapon_RSDarkStar_ActorFire Fire;

    if (Zed == None || Zed.bDeleteMe)
        return;

    // Check whether this Zed already has a Dark Star fire actor.
    for (i = 0; i < Zed.Attached.Length; i++)
    {
        Fire = Weapon_RSDarkStar_ActorFire(Zed.Attached[i]);

        if (Fire != None && !Fire.bDeleteMe && Fire.Victim == Zed)
        {
            Fire.SetFuel(4.0);
            return;
        }
    }

    // Spawn the existing Dark Star actor fire.
    Fire = Spawn(
        class'Weapon_RSDarkStar_ActorFire',
        AuraOwner,
        ,
        Zed.Location,
        Zed.Rotation
    );

    if (Fire == None)
        return;

    // The aura handles all damage separately.
    Fire.Damage = 0;
    Fire.DamageType = class'Weapon_RSDarkStar_DTAura';

    Fire.SetFuel(4.0);
    Fire.Initialize(Zed);
}


//=============================================================================
// AURA DAMAGE
//=============================================================================

event Timer()
{
    local KFMonster Zed;
    local Weapon_RSDarkStar_IERampage Effect;

    if (Role != ROLE_Authority)
        return;

    if (AuraOwner == None || AuraOwner.bDeleteMe)
    {
        Destroy();
        return;
    }

    foreach CollidingActors(
        class'KFMonster',
        Zed,
        AuraRadius,
        AuraOwner.Location
    )
    {
        if (Zed == None || Zed.bDeleteMe || Zed.Health <= 0)
            continue;

        if (VSize(Zed.Location - AuraOwner.Location) > AuraRadius)
            continue;

        // Apply the aura's direct damage.
        Zed.TakeDamage(
            AuraDamage,
            AuraOwner,
            Zed.Location,
            vect(0,0,0),
            class'Weapon_RSDarkStar_DTAura'
        );

        // Keep the Zed visually ignited.
        IgniteZed(Zed);
        ApplyAuraBurner(Zed);
    }

    // Spawn a new floor effect every interval.
    Effect = Spawn(
        class'BW_WD002_KF.Weapon_RSDarkStar_IERampage',
        AuraOwner,
        ,
        AuraOwner.Location - vect(0,0,1) * AuraOwner.CollisionHeight,
        AuraOwner.Rotation + rot(16384,0,0)
    );

    if (Effect != None)
        Effect.SetBase(AuraOwner);
}

function ApplyAuraBurner(KFMonster Zed)
{
    local int i;
    local Weapon_RSDarkStar_AuraBurner Burner;

    if (Zed == None || Zed.bDeleteMe)
        return;

    for (i = 0; i < Zed.Attached.Length; i++)
    {
        Burner = Weapon_RSDarkStar_AuraBurner(Zed.Attached[i]);

        if (Burner != None)
        {
            Burner.Refresh();
            return;
        }
    }

    Burner = Spawn(
        class'BW_WD002_KF.Weapon_RSDarkStar_AuraBurner',
        Zed,
        ,
        Zed.Location
    );

    if (Burner != None)
        Burner.Initialize(Zed);
}


//=============================================================================
// RAMPAGE FLOOR EFFECT
//=============================================================================

function SpawnRampageEffect()
{
    local Weapon_RSDarkStar_IERampage Effect;

    if (AuraOwner == None || AuraOwner.bDeleteMe)
        return;

    Effect = Spawn(
        class'BW_WD002_KF.Weapon_RSDarkStar_IERampage',
        AuraOwner,
        ,
        AuraOwner.Location,
        rot(0,0,0)
    );

    if (Effect != None)
        Effect.SetBase(AuraOwner);
}


//=============================================================================
// DEFAULT PROPERTIES
//=============================================================================

defaultproperties
{
    AuraRadius=512.000000
    AuraDamage=1
    DamageInterval=1.000000

    bHidden=True
    bCollideActors=False
    bBlockActors=False
    bBlockPlayers=False
    RemoteRole=ROLE_None
}