class Weapon_HVCLightningGun_Pickup extends BallisticPickup;

defaultproperties
{
	AmmoMesh=StaticMesh'BWKF_WD004_HVC6_SM.HVC_ClipPickup_SM'
	InventoryType=Class'BW_WD004_KF.Weapon_HVCLightningGun_Main'
	PickupSound=Sound'BWKF_WD004_HVC6_SN.LightningGun.LG-Pullout'
	StaticMesh=StaticMesh'BWKF_WD004_HVC6_SM.HVC_MainPickup_SM'
	AtelierMesh=StaticMesh'BWKF_WD004_HVC6_SM.HVC_MainAtelier_SM'
	DrawScale=0.280000
	AtelierMeshScale=0.150000
	
	Weight=12.000000
	cost=2000
	AmmoCost=20
	BuyClipSize=5
	PowerValue=80
	SpeedValue=100
	RangeValue=100
	Description="HVC-Mk9 Lightning Gun"
	ItemName="HVC-Mk9 Lightning Gun"
	ItemShortName="HVC-Mk9 Lightning Gun"
	AmmoItemName="HVC-Mk9 Lightning Cell"
	PickupMessage="You picked up the HVC-Mk9 Lightning Gun"
	PickupForce="AssaultRiflePickup"
	CollisionRadius=35.000000
	CollisionHeight=5.000000
	EquipmentCategoryID=7
	CorrespondingPerkIndex=7
}
