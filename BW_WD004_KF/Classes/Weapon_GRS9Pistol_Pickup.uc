class Weapon_GRS9Pistol_Pickup extends BallisticPickup;

function Inventory SpawnCopy(Pawn Other)
{
	local Inventory I;
	local Inventory Result;

	for (I = Other.Inventory; I != None; I = I.Inventory)
	{
		if (Weapon_GRS9DualPistol_Main(I) != None)
			return None;

		if (Weapon_GRS9Pistol_Main(I) != None)
		{
			InventoryType = Class'Weapon_GRS9DualPistol_Main';

			Result = Super.SpawnCopy(Other);

			InventoryType = Default.InventoryType;

			return Result;
		}
	}

	InventoryType = Default.InventoryType;

	return Super.SpawnCopy(Other);
}


defaultproperties
{
	Weight=4.000000
	cost=600
	AmmoCost=20
	BuyClipSize=18
	PowerValue=30
	SpeedValue=40
	RangeValue=40
	Description="GRS-9 Pistol"
	ItemName="GRS-9 Pistol"
	ItemShortName="GRS-9 Pistol"
	AmmoItemName="9mm JHP Bullets"
	AmmoMesh=StaticMesh'BWKF_WD004_GRS9_SM.Pickups.GRS9_ClipPickup_SM'
	InventoryType=Class'BW_WD004_KF.Weapon_GRS9Pistol_Main'
	PickupMessage="You got the GRS-9 Pistol"
	PickupForce="AssaultRiflePickup"
	StaticMesh=StaticMesh'BWKF_WD004_GRS9_SM.Pickups.GRS9_MainPickup_SM'
	AtelierMesh=StaticMesh'BWKF_WD004_GRS9_SM.Pickups.GRS9_MainAtelier_SM'
	DrawScale=1.200000
	AtelierMeshScale=2.000000
	CollisionRadius=35.000000
	CollisionHeight=5.000000
	PickupSound=Sound'BWKF_WD004_GRS9_SN.GRS9.Glk-Pullout'
	EquipmentCategoryID=5
	CorrespondingPerkIndex=5
}