class Weapon_R9A1Rifle_Pickup extends BallisticPickup;

var byte SavedWeaponMode;
var bool bHasSavedWeaponMode;

function InitDroppedPickupFor(Inventory Inv)
{
    local Weapon_R9A1Rifle_Main R9;

    Super.InitDroppedPickupFor(Inv);

    R9 = Weapon_R9A1Rifle_Main(Inv);

    if (R9 != None)
    {
        SavedWeaponMode = R9.CurrentWeaponMode;
        bHasSavedWeaponMode = true;
    }
}

defaultproperties
{
	Weight=6.000000
	cost=600
	AmmoCost=20
	BuyClipSize=8
	PowerValue=70
	SpeedValue=30
	RangeValue=80
	Description="R9A1 Rangers Rifle"
	ItemName="R9A1 Rangers Rifle"
	ItemShortName="R9A1 Rangers Rifle"
	AmmoItemName="R9A1 Rounds and Battery Pack"
	AmmoMesh=StaticMesh'BWKF_WD002_R9A1_SM.Pickups.R9A1_ClipPickup_SM'
	InventoryType=Class'BW_WD002_KF.Weapon_R9A1Rifle_Main'
	PickupMessage="You got the R9A1 Rangers Rifle"
	PickupForce="AssaultRiflePickup"
	StaticMesh=StaticMesh'BWKF_WD002_R9A1_SM.Pickups.R9A1_MainPickup_SM'
	AtelierMesh=StaticMesh'BWKF_WD002_R9A1_SM.Pickups.R9A1_MainAtelier_SM'
	DrawScale=0.200000
	AtelierMeshScale=0.200000
	CollisionRadius=35.000000
	CollisionHeight=5.000000
	PickupSound=Sound'BWKF_WD002_R9A1_SN.R9A1.USSR-Pullout'
	EquipmentCategoryID=7
	CorrespondingPerkIndex=7
}
