class Weapon_M806DualPistol_Pickup extends BallisticPickup;

defaultproperties
{
	Weight=4.000000
	cost=300
	AmmoCost=20
	BuyClipSize=8
	PowerValue=30
	SpeedValue=40
	RangeValue=40
	Description="A Pair of M806A2 Pistols"
	ItemName="Dual M806A2 Pistols"
	ItemShortName="Dual M806A2 Pistols"
	AmmoItemName=".45 high velocity M806 bullets"
	AmmoMesh=StaticMesh'BWKF_WD001_M806_SM.M806_ClipPickup_SM'
	InventoryType=Class'BW_WD001_KF.Weapon_M806DualPistol_Main'
	PickupMessage="You got two M806A2 Pistols"
	PickupForce="AssaultRiflePickup"
	StaticMesh=StaticMesh'BWKF_WD001_M806_SM.M806_MainPickup_SM'
	AtelierMesh=StaticMesh'BWKF_WD001_M806_SM.M806_MainAtelier_SM'
	CollisionRadius=35.000000
	CollisionHeight=5.000000
	PickupSound=Sound'BWKF_WD001_M806_SN.M806Pullout'
	EquipmentCategoryID=2
	CorrespondingPerkIndex=2
	AtelierMeshScale=2.000000
}
