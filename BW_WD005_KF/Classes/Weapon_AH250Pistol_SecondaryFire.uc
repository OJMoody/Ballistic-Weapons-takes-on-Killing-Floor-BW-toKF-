class Weapon_AH250Pistol_SecondaryFire extends KFFire;


//=============================================================================
// SECONDARY FIRE
//=============================================================================

simulated function ModeDoFire()
{
    local Weapon_AH250Pistol_Main AH250;

    AH250 = Weapon_AH250Pistol_Main(Weapon);

    if (AH250 == None)
        return;

    AH250.RequestLaserToggle();
}

simulated function bool AllowFire()
{
	local Weapon_AH250Pistol_Main AH250;

	AH250 = Weapon_AH250Pistol_Main(Weapon);

	if (AH250 != None)
	{
		if (AH250.bIsReloading)
			return false;

		if (AH250.bLaserToggleInProgress)
			return false;

		if (AH250.IsHoldingMelee())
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
    AmmoClass=Class'BW_WD005_KF.Weapon_AH250Pistol_Ammo'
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