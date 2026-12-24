class Weapon_XMV850Minigun_Pickup extends BallisticPickup;

defaultproperties
{
	Weight=15.000000
	cost=3800
	AmmoCost=100
	BuyClipSize=100
	PowerValue=100
	SpeedValue=100
	RangeValue=60
	Description="XMV-850 Minigun"
	ItemName="XMV-850 Minigun"
	ItemShortName="XMV-850 Minigun"
	AmmoItemName="5.56mm Minigun Rounds"
	AmmoMesh=StaticMesh'BWKF_WD002_XMV_SM.Pickups.XMV850_ClipPickup_SM'
	InventoryType=Class'BW_WD002_KF.Weapon_XMV850Minigun_Main'
	PickupMessage="You picked up the XMV-850 Minigun"
	PickupForce="AssaultRiflePickup"
	StaticMesh=StaticMesh'BWKF_WD002_XMV_SM.Pickups.XMV850_MainPickup_SM'
	AtelierMesh=StaticMesh'BWKF_WD002_XMV_SM.Pickups.XMV850_MainAtelier_SM'
	DrawScale=0.300000
	AtelierMeshScale=0.150000
	CollisionRadius=35.000000
	CollisionHeight=5.000000
	PickupSound=Sound'BWKF_WD002_XMV_SN.XMV850.XMV-Pullout'
	EquipmentCategoryID=3
	CorrespondingPerkIndex=3
}
