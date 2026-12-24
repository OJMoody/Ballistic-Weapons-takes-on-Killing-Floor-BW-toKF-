class Weapon_GRS9DualPistol_Pickup extends BallisticPickup;

defaultproperties
{
	Weight=8.000000
	cost=1200
	AmmoCost=20
	BuyClipSize=18
	PowerValue=30
	SpeedValue=40
	RangeValue=40
	Description="Dual GRS-9 Pistols"
	ItemName="Dual GRS-9 Pistols"
	ItemShortName="Dual GRS-9 Pistols"
	AmmoItemName="9mm JHP Bullets"
	AmmoMesh=StaticMesh'BWKF_WD004_GRS9_SM.Pickups.GRS9_ClipPickup_SM'
	InventoryType=Class'BW_WD004_KF.Weapon_GRS9DualPistol_Main'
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
