class Weapon_AH250Pistol_Pickup extends BallisticPickup;

defaultproperties
{
	Weight=3.000000
	cost=500
	AmmoCost=20
	BuyClipSize=8
	PowerValue=30
	SpeedValue=40
	RangeValue=40
	Description="AH250 'Hawk' Assault Pistol"
	ItemName="AH250 'Hawk' Assault Pistol"
	ItemShortName="AH250 Pistol"
	AmmoItemName=".44 Magnum Rounds"
	AmmoMesh=StaticMesh'BWKF_WD005_AH250_SM.pickups.AH250_ClipPickup_SM'
	InventoryType=Class'BW_WD005_KF.Weapon_AH250Pistol_Main'
	PickupMessage="You got the AH250 Assault Pistol"
	PickupForce="AssaultRiflePickup"
	StaticMesh=StaticMesh'BWKF_WD005_AH250_SM.pickups.AH250_MainPickup_SM'
	AtelierMesh=StaticMesh'BWKF_WD005_AH250_SM.pickups.AH250_MainAtelier_SM'
	CollisionRadius=35.000000
	CollisionHeight=5.000000
	PickupSound=Sound'BWKF_WD005_AH250_SN.Eagle-Pullout'
	EquipmentCategoryID=2
	CorrespondingPerkIndex=2
	AtelierMeshScale=2.000000
}
