class Weapon_Wilson41_Pickup extends BallisticPickup;

function inventory SpawnCopy( pawn Other )
{
	local Inventory I;
	local Inventory Result;

	For( I=Other.Inventory; I!=None; I=I.Inventory )
	{
		if(Weapon_Wilson41Dual_Main(I)!=None)
		{
			return None;
		}

		if(Weapon_Wilson41_Main(I)!=None)
		{
			InventoryType = Class'Weapon_Wilson41Dual_Main';
			I.Destroy();

			Result = Super.SpawnCopy(Other);
			return Result;
		}
	}

	InventoryType = Default.InventoryType;
	return Super.SpawnCopy(Other);
}

defaultproperties
{
	Weight=4.000000
	cost=400
	AmmoCost=20
	BuyClipSize=9
	PowerValue=30
	SpeedValue=40
	RangeValue=40
	SecondaryAmmoCost=10
	Description="Wilson 41-DB LeMat Revolver"
	ItemName="Wilson 41-DB LeMat Revolver"
	ItemShortName="Wilson 41 Revolver"
	AmmoItemName=".41 Wilson DB Bullets"
	SecondaryAmmoShortName="16 Gauge Shells"
	AmmoMesh=StaticMesh'BWKF_WD001_Wilson_SM.Wilson41_ClipPickup_SM'
	InventoryType=Class'BW_WD001_KF.Weapon_Wilson41_Main'
	PickupMessage="You got the Wilson 41-DB LeMat Revolver"
	PickupForce="AssaultRiflePickup"
	StaticMesh=StaticMesh'BWKF_WD001_Wilson_SM.Wilson41_MainPickup_SM'
	AtelierMesh=StaticMesh'BWKF_WD001_Wilson_SM.Wilson41_MainAtelier_SM'
	AtelierMeshScale=2.000000
	CollisionRadius=35.000000
	CollisionHeight=5.000000
	PickupSound=Sound'BWKF_WD001_M806_SN.M806Pullout'
	EquipmentCategoryID=2
	CorrespondingPerkIndex=2
}
