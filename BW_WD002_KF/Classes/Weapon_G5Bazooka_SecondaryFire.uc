class Weapon_G5Bazooka_SecondaryFire extends KFFire;

simulated function ModeDoFire()
{
    local Weapon_G5Bazooka_Main G5;

    G5 = Weapon_G5Bazooka_Main(Weapon);

    if (G5 == None)
        return;

    G5.RequestLaserToggle();
}

simulated function bool AllowFire()
{
    local Weapon_G5Bazooka_Main G5;

    G5 = Weapon_G5Bazooka_Main(Weapon);

    if (G5 == None)
        return false;

    if (G5.bIsReloading || G5.bLaserToggleInProgress)
        return false;

    return Super.AllowFire();
}

defaultproperties
{
    FireRate=0.650000
    AmmoPerFire=0

    FireAnim="LightOnOff"
    FireAnimRate=1.000000

    FireSound=None
    FlashEmitterClass=None

    DamageMin=0
    DamageMax=0
    Momentum=0
    Spread=0.000000
    SpreadStyle=SS_None

    bFiringDoesntAffectMovement=True
    bDoClientRagdollShotFX=False
}