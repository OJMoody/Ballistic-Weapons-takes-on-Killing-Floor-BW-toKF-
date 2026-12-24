class Weapon_RSDarkStar_Pickup extends BallisticPickup;

defaultproperties
{
	Weight=9.000000
	cost=1300
	AmmoCost=50
	BuyClipSize=60
	PowerValue=90
	SpeedValue=30
	RangeValue=60
	Description="Dark Star"
	ItemName="Dark Star"
	ItemShortName="Dark Star"
	AmmoItemName="Blood Diamond"
	AmmoMesh=StaticMesh'BWKF_WD002_RSDS_SM.Pickups.DarkStar_ClipPickup_SM'
	InventoryType=Class'BW_WD002_KF.Weapon_RSDarkStar_Main'
	PickupMessage="You got the Dark Star"
	PickupForce="AssaultRiflePickup"
	StaticMesh=StaticMesh'BWKF_WD002_RSDS_SM.Pickups.DarkStar_MainPickup_SM'
	AtelierMesh=StaticMesh'BWKF_WD002_RSDS_SM.Pickups.DarkStar_MainAtelier_SM'
	DrawScale=0.300000
	AtelierMeshScale=0.300000
	CollisionRadius=35.000000
	CollisionHeight=5.000000
	PickupSound=Sound'BWKF_WD002_RSDS_SN.RSDS.Dark-Pullout'
	EquipmentCategoryID=5
	CorrespondingPerkIndex=5
}
