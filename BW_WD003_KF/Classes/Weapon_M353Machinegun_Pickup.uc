class Weapon_M353Machinegun_Pickup extends BallisticPickup;

defaultproperties
{
	Weight=11.000000
	cost=1100
	AmmoCost=50
	BuyClipSize=100
	PowerValue=90
	SpeedValue=30
	RangeValue=60
	Description="M353 'Guardian' Machinegun"
	ItemName="M353 'Guardian' Machinegun"
	ItemShortName="M353 'Guardian' Machinegun"
	AmmoItemName="5.56mm MG Belt Ammo"
	AmmoMesh=StaticMesh'BWKF_WD003_M353_SM.Pickups.M353_ClipPickup_SM'
	InventoryType=Class'BW_WD003_KF.Weapon_M353Machinegun_Main'
	PickupMessage="You got the M353 Machinegun"
	PickupForce="AssaultRiflePickup"
	StaticMesh=StaticMesh'BWKF_WD003_M353_SM.Pickups.M353_MainPickup_SM'
	AtelierMesh=StaticMesh'BWKF_WD003_M353_SM.Pickups.M353_MainAtelier_SM'
	DrawScale=0.500000
	AtelierMeshScale=0.500000
	CollisionRadius=35.000000
	CollisionHeight=5.000000
	PickupSound=Sound'BWKF_WD003_M353_SN.M353.M353-Pullout'
	EquipmentCategoryID=3
	CorrespondingPerkIndex=3
}
