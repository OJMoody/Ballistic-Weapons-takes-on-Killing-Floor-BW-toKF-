class Weapon_MarlinRifle_Pickup extends BallisticPickup;

function Inventory SpawnCopy(Pawn Other)
{
    local Inventory I;
    local Inventory Result;

    for (I = Other.Inventory; I != None; I = I.Inventory)
    {
        // Already owns the Dual Marlin: reject pickup.
        if (Weapon_MarlinDualRifle_Main(I) != None)
            return None;

        // Owns the single Marlin: replace it with the Dual Marlin.
        if (Weapon_MarlinRifle_Main(I) != None)
        {
            InventoryType = Class'BW_WD002_KF.Weapon_MarlinDualRifle_Main';

            Result = Super.SpawnCopy(Other);
            return Result;
        }
    }

    // Owns neither: give the normal single Marlin.
    InventoryType = Default.InventoryType;
    return Super.SpawnCopy(Other);
}


defaultproperties
{
	Weight=6.000000
	cost=700
	AmmoCost=50
	BuyClipSize=50
	PowerValue=90
	SpeedValue=30
	RangeValue=60
	Description="Redwood 6000 'Deermaster'"
	ItemName="Redwood 6000 'Deermaster'"
	ItemShortName="Redwood 6000 'Deermaster'"
	AmmoItemName="Redwood 6000 Rounds"
	AmmoMesh=StaticMesh'BWKF_WD002_Marlin_SM.Pickups.Marlin_AmmoPickup_SM'
	InventoryType=Class'BW_WD002_KF.Weapon_MarlinRifle_Main'
	PickupMessage="You got the Redwood 6000 'Deermaster'"
	PickupForce="AssaultRiflePickup"
	StaticMesh=StaticMesh'BWKF_WD002_Marlin_SM.Pickups.Marlin_MainPickup_SM'
	AtelierMesh=StaticMesh'BWKF_WD002_Marlin_SM.Pickups.Marlin_MainAtelier_SM'
	DrawScale=1.000000
	CollisionRadius=35.000000
	CollisionHeight=5.000000
	PickupSound=Sound'BWKF_WD002_Marlin_SN.Marlin.Mar-Pullout'
	EquipmentCategoryID=2
	CorrespondingPerkIndex=2
}
