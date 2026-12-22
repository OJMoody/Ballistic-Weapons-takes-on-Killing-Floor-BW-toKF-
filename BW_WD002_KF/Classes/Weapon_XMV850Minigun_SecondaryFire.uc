class Weapon_XMV850Minigun_SecondaryFire extends KFFire;


//=============================================================================
// PRE-SPIN TOGGLE
//=============================================================================

simulated function bool AllowFire()
{
    return true;
}

simulated event ModeDoFire()
{
    local Weapon_XMV850Minigun_Main XMV;

    XMV = Weapon_XMV850Minigun_Main(Weapon);

    if (XMV == None)
        return;

    XMV.bPreSpin = !XMV.bPreSpin;

    NextFireTime = Level.TimeSeconds + FireRate;
}


//=============================================================================
// DEFAULT PROPERTIES
//=============================================================================

defaultproperties
{
    FireRate=0.300000
    AmmoPerFire=0
    bWaitForRelease=True
    bFireOnRelease=False
    bModeExclusive=False
}