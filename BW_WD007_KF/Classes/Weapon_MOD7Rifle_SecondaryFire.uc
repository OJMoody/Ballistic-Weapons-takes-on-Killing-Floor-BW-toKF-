class Weapon_MOD7Rifle_SecondaryFire extends KFFire;


//=============================================================================
// SECONDARY FIRE
//=============================================================================

simulated function ModeDoFire()
{
    local Weapon_MOD7Rifle_Main MOD7;

    MOD7 = Weapon_MOD7Rifle_Main(Weapon);

    if (MOD7 == None)
        return;

    MOD7.RequestLaserToggle();
}

simulated function bool AllowFire()
{
	local Weapon_MOD7Rifle_Main MOD7;

	MOD7 = Weapon_MOD7Rifle_Main(Weapon);

	if (MOD7 != None)
	{
		if (MOD7.bIsReloading)
			return false;

		if (MOD7.bLaserToggleInProgress)
			return false;

		if (MOD7.IsHoldingMelee())
			return false;
	}

	return true;
}



//=============================================================================
// DEFAULT PROPERTIES
//=============================================================================

defaultproperties
{
    FireRate=0.650000
    AmmoClass=Class'BW_WD007_KF.Weapon_MOD7Rifle_Ammo'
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