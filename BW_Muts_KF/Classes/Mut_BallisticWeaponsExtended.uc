class Mut_BallisticWeaponsExtended extends Mut_BallisticWeapons
    config(BW_Core_KF);

function bool IsGrenadeClassAllowed(class<BallisticHandGrenade> GrenadeClass)
{
    if (GrenadeClass == class'BW_WD000_KF.Utility_G28Aerosol_Main')
        return true;

    return Super.IsGrenadeClassAllowed(GrenadeClass);
}

defaultproperties
{
	GroupName="KF-BW"
	FriendlyName="[BWMod] Ballistic Weapons - Extended Edition"
	Description="Ballistic Weapons Extended Edition Mutator. This pack comes with a Larger Selection of Ballistic Weapons that can be originally be found as part of Official Ballistic Weapons V25 for UT2004 as well as a range of weapons created by the Ballistic Weapons Community beyond the Original Collection (With a few Extras) adapted to fit the Killing Floor Asthetic. This Mutator contains 98 Weapons, 8 Grenades/Utility and a Custom Stimpack and Welder themed to Ballistic Weapons. This pack Brings Weapon Drop 1 through 7 into one full mutator"
	bAddToServerPackages=True
	bAlwaysRelevant=True
	RemoteRole=ROLE_SimulatedProxy
	bNetNotify=True

	BWTraderWeapons(56)=(PickupClass=Class'BW_WD005_KF.Weapon_AH250Pistol_Pickup',TraderList=2)
	BWTraderWeapons(57)=(PickupClass=Class'BW_WD007_KF.Weapon_MOD7Rifle_Pickup',TraderList=2)
}