class Mut_BallisticWeaponsUltimate extends Mut_BallisticWeaponsExtended
    config(BW_Core_KF);

function bool IsGrenadeClassAllowed(class<BallisticHandGrenade> GrenadeClass)
{
    if (GrenadeClass == class'BW_WD000_KF.Utility_NRXGrenade_Main')
        return true;

    return Super.IsGrenadeClassAllowed(GrenadeClass);
}

defaultproperties
{
	GroupName="KF-BW"
	FriendlyName="[BWMod] Ballistic Weapons - Ultimate Edition"
	Description="Ballistic Weapons Ultimate Edition Mutator. This pack comes with the Largest Selection of Ballistic Weapons that can be originally be found as part of Official Ballistic Weapons V25 for UT2004 as well as all of the weapons created by the Ballistic Weapons Community beyond the Original Collection (With a few Extras) adapted to fit the Killing Floor Asthetic. This Mutator contains over 150 Weapons, 10 Grenades/Utility and a Custom Stimpack and Welder themed to Ballistic Weapons. This pack Brings all Weapon Drops into one full mutator"
	bAddToServerPackages=True
	bAlwaysRelevant=True
	RemoteRole=ROLE_SimulatedProxy
	bNetNotify=True
}