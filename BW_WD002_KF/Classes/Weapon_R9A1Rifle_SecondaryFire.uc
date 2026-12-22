class Weapon_R9A1Rifle_SecondaryFire extends KFFire;

//=============================================================================
// ALTERNATIVE SIGHT ADS
//=============================================================================

simulated function bool AllowFire()
{
    return true;
}

simulated event ModeDoFire()
{
    local Weapon_R9A1Rifle_Main R9A1;

    R9A1 = Weapon_R9A1Rifle_Main(Weapon);

    if (R9A1 == None)
        return;

    R9A1.ToggleR9Sight();
}

defaultproperties
{
    AmmoPerFire=0
    FireRate=0.25
    bWaitForRelease=True
}