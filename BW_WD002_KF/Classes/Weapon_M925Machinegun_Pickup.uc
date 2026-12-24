class Weapon_M925Machinegun_Pickup extends BallisticPickup;

defaultproperties
{
	Weight=10.000000
	cost=900
	AmmoCost=50
	BuyClipSize=50
	PowerValue=90
	SpeedValue=30
	RangeValue=60
	Description="M925 Machinegun"
	ItemName="M925 Machinegun"
	ItemShortName="M925 Machinegun"
	AmmoItemName=".50 MG Belt Ammo"
	AmmoMesh=StaticMesh'BWKF_WD002_M925_SM.Pickups.M925_ClipPickup_SM'
	InventoryType=Class'BW_WD002_KF.Weapon_M925Machinegun_Main'
	PickupMessage="You got the M925 Machinegun"
	PickupForce="AssaultRiflePickup"
	StaticMesh=StaticMesh'BWKF_WD002_M925_SM.Pickups.M925_MainPickup_SM'
	AtelierMesh=StaticMesh'BWKF_WD002_M925_SM.Pickups.M925_MainAtelier_SM'
	DrawScale=0.200000
	AtelierMeshScale=0.150000
	CollisionRadius=35.000000
	CollisionHeight=5.000000
	PickupSound=Sound'BWKF_WD002_M925_SN.M925.M925-Pullout'
	EquipmentCategoryID=3
	CorrespondingPerkIndex=3
}
