class Weapon_RSDarkStar_Pickup extends BallisticPickup;

defaultproperties
{
	Weight=10.000000
	cost=900
	AmmoCost=50
	BuyClipSize=50
	PowerValue=90
	SpeedValue=30
	RangeValue=60
	Description="Dark Star"
	ItemName="Dark Star"
	ItemShortName="Dark Star"
	AmmoItemName=".50 MG Belt Ammo"
	AmmoMesh=StaticMesh'BWKF_M925_SM.Pickups.M925_ClipPickup_SM'
	InventoryType=Class'BW_WD002_KF.Weapon_RSDarkStar_Main'
	PickupMessage="You got the Dark Star"
	PickupForce="AssaultRiflePickup"
	StaticMesh=StaticMesh'BWKF_M925_SM.Pickups.M925_MainPickup_SM'
	DrawScale=0.200000
	CollisionRadius=35.000000
	CollisionHeight=5.000000
	PickupSound=Sound'BWKF_M925_SN.M925.M925-Pullout'
	EquipmentCategoryID=5
	CorrespondingPerkIndex=0
}
