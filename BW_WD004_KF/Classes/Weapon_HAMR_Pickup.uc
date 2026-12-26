class Weapon_HAMR_Pickup extends BallisticPickup;

defaultproperties
{
	AmmoMesh=StaticMesh'BWKF_WD004_HAMR_SM.HAMR_MainPickup_SM'
	InventoryType=Class'BW_WD004_KF.Weapon_HAMR_Main'
	PickupSound=Sound'BWKF_WD004_HAMR_SN.HAMR.Art-Pullout'
	StaticMesh=StaticMesh'BWKF_WD004_HAMR_SM.HAMR_MainPickup_SM'
	AtelierMesh=StaticMesh'BWKF_WD004_HAMR_SM.HAMR_MainAtelier_SM'
	DrawScale=0.225000
	AtelierMeshScale=0.150000
	
	Weight=13.000000
	cost=1600
	AmmoCost=20
	BuyClipSize=5
	PowerValue=90
	SpeedValue=20
	RangeValue=80
	Description="J2329-HAMR"
	ItemName="J2329-HAMR"
	ItemShortName="J2329-HAMR"
	AmmoItemName="12 Gauge Shells"
	PickupMessage="You picked up the J2329-HAMR"
	PickupForce="AssaultRiflePickup"
	CollisionRadius=35.000000
	CollisionHeight=5.000000
	EquipmentCategoryID=6
	CorrespondingPerkIndex=6
}
