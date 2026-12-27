//=============================================================================
// Weapon_G5Bazooka_SeekerDamageHull
//
// KF1 port of the original G5MortarDamageHull.
//
// Original author: Nolan "Dark Carnivour" Richert.
// Original copyright (c) 2005 RuneStorm.
//=============================================================================
class Weapon_G5Bazooka_SeekerDamageHull extends Triggers;


//=============================================================================
// DAMAGE
//=============================================================================

event TakeDamage(
    int Damage,
    Pawn EventInstigator,
    vector HitLocation,
    vector Momentum,
    class<DamageType> DamageType,
    optional int HitIndex
)
{
    if (Projectile(Base) != None)
    {
        Base.TakeDamage(
            Damage,
            EventInstigator,
            HitLocation,
            Momentum,
            DamageType
        );
    }
    else if (Projectile(Owner) != None)
    {
        Owner.TakeDamage(
            Damage,
            EventInstigator,
            HitLocation,
            Momentum,
            DamageType
        );
    }
}


//=============================================================================
// DEFAULT PROPERTIES
//=============================================================================

defaultproperties
{
    bCanBeDamaged=True
    bHardAttach=True
    CollisionRadius=8.000000
    CollisionHeight=8.000000
    bProjTarget=True
}