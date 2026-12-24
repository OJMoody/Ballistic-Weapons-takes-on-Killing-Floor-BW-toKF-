class Weapon_BOGPistol_Pickup extends BallisticPickup;

var byte SavedWeaponMode;
var bool bHasSavedWeaponMode;

function InitDroppedPickupFor(Inventory Inv)
{
	local Weapon_BOGPistol_Main BOGP;

	Super.InitDroppedPickupFor(Inv);

	BOGP = Weapon_BOGPistol_Main(Inv);

	if (BOGP != None)
	{
		SavedWeaponMode = BOGP.CurrentWeaponMode;
		bHasSavedWeaponMode = true;

		if (BOGP.Skins[3] != None)
			Skins[3] = BOGP.Skins[3];
	}
}

defaultproperties
{
	Weight=4.000000
	cost=400
	AmmoCost=40
	BuyClipSize=2
	PowerValue=30
	SpeedValue=40
	RangeValue=40
	Description="BORT-85 Grenade Pistol"
	ItemName="BORT-85 Grenade Pistol"
	ItemShortName="BORT-85 Grenade Pistol"
	AmmoItemName="BORT-85 Grenades"
	AmmoMesh=StaticMesh'BWKF_WD001_BOGP_SM.BOGP_ClipPickup_SM'
	InventoryType=Class'BW_WD001_KF.Weapon_BOGPistol_Main'
	PickupMessage="You got the BORT-85 MP Grenade Pistol"
	PickupForce="AssaultRiflePickup"
	StaticMesh=StaticMesh'BWKF_WD001_BOGP_SM.BOGP_MainPickup_SM'
	AtelierMesh=StaticMesh'BWKF_WD001_BOGP_SM.BOGP_MainAtelier_SM'
	CollisionRadius=35.000000
	CollisionHeight=5.000000
	PickupSound=Sound'BWKF_WD001_M806_SN.M806Pullout'
	EquipmentCategoryID=7
	CorrespondingPerkIndex=7
	AtelierMeshScale=2.000000
}
