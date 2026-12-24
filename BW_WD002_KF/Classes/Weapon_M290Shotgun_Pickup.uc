class Weapon_M290Shotgun_Pickup extends BallisticPickup;

defaultproperties
{
	AmmoMesh=StaticMesh'BWKF_WD002_M290_SM.M290_ClipPickup_SM'
	InventoryType=Class'BW_WD002_KF.Weapon_M290Shotgun_Main'
	PickupSound=Sound'BWKF_WD002_M290_SN.M290.M290Pullout'
	StaticMesh=StaticMesh'BWKF_WD002_M290_SM.M290_MainPickup_SM'
	AtelierMesh=StaticMesh'BWKF_WD002_M290_SM.M290_MainAtelier_SM'
	DrawScale=0.150000
	AtelierMeshScale=0.150000
	
	Weight=12.000000
	cost=1200
	AmmoCost=20
	BuyClipSize=10
	PowerValue=30
	SpeedValue=40
	RangeValue=40
	Description="M290 Shotgun"
	ItemName="M290 Shotgun"
	ItemShortName="M290 Shotgun"
	AmmoItemName="12 Gauge Shells"
	PickupMessage="You got the M290 Shotgun"
	PickupForce="AssaultRiflePickup"
	CollisionRadius=35.000000
	CollisionHeight=5.000000
	EquipmentCategoryID=1
	CorrespondingPerkIndex=1
}
