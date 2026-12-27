class Weapon_G5Bazooka_Pickup extends BallisticPickup;

defaultproperties
{
	AmmoMesh=StaticMesh'BWKF_WD004_HAMR_SM.HAMR_MainPickup_SM'
	InventoryType=Class'BW_WD002_KF.Weapon_G5Bazooka_Main'
	PickupSound=Sound'BWKF_WD002_G5B_SN.G5.G5-Pullout'
	StaticMesh=StaticMesh'BWKF_WD004_HAMR_SM.HAMR_MainPickup_SM'
	AtelierMesh=StaticMesh'BWKF_WD004_HAMR_SM.HAMR_MainAtelier_SM'
	DrawScale=0.50000
	AtelierMeshScale=0.150000
	
	Weight=13.000000
	cost=1600
	AmmoCost=20
	BuyClipSize=5
	PowerValue=90
	SpeedValue=20
	RangeValue=80
	Description="G5 Missile Launcher"
	ItemName="G5 Missile Launcher"
	ItemShortName="G5 Missile Launcher"
	AmmoItemName="G5 Rockets"
	PickupMessage="You picked up the G5 Missile Launcher"
	PickupForce="AssaultRiflePickup"
	CollisionRadius=35.000000
	CollisionHeight=5.000000
	EquipmentCategoryID=6
	CorrespondingPerkIndex=6
}
