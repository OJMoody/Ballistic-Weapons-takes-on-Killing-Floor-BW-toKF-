class Weapon_Wilson41_Main extends BallisticWeapon;

simulated function int GetAltAmmoChamber()
{
    return AltAmmoLoaded;
}

function bool HandlePickupQuery( pickup Item )
{
	if ( Item.InventoryType == Class )
	{
		if ( KFPlayerController(Instigator.Controller) != none )
		{
			KFPlayerController(Instigator.Controller).PendingAmmo = WeaponPickup(Item).AmmoAmount[0];
		}

		return false; // Allow to "pickup" so this weapon can be replaced with dual deagle.
	}

	return Super.HandlePickupQuery(Item);
}

//=============================================================================
// DEFAULT PROPERTIES
//=============================================================================

defaultproperties
{
    FireModeClass(0)=Class'BW_WD001_KF.Weapon_Wilson41_PrimaryFire'
    FireModeClass(1)=Class'BW_WD001_KF.Weapon_Wilson41_SecondaryFire'
    MeleeFireClass=Class'BW_WD001_KF.Weapon_Wilson41_MeleeFire'
    PickupClass=Class'BW_WD001_KF.Weapon_Wilson41_Pickup'
    AttachmentClass=Class'BW_WD001_KF.Weapon_Wilson41_Attachment'
	
	bHasSecondaryAmmo=True
	AltAmmoLoaded=1
	bReduceMagAmmoOnSecondaryFire=False
	
	WeaponReloadAnim=Reload_SingleFlare
    ItemName="Wilson 41-DB LeMat Revolver"
    Description="An expensive remake of an exceptionally old weapon, the Wilson 41-DB was designed for collectors and procurers of rare items from the early days of human firearms. Manufactured by the Edwinson & Sons arms co, this firearm is of high quality, sparse quantity and very high price. Never used in any military or law enforcement organisation, the Wilson 'DiamondBack', is still capable of causing damage. With a 9 cylinder revolver and single 16 gauge shotgun chamber for desperate moments, this weapon can still stop many opponents.""

    MagCapacity=9

    Mesh=Mesh'BWKF_WD001_Wilson_A.Wilson_FP_Mesh'

	WeaponModes(0)=(ModeName="Semi",ModeID="WM_SemiAuto",Value=1.000000)
	WeaponModes(1)=(ModeName="Burst",ModeID="WM_Burst",Value=3.000000,bUnavailable=True)
	WeaponModes(2)=(ModeName="Auto",ModeID="WM_FullAuto",bUnavailable=True)
	CurrentWeaponMode=0

    Priority=4
    InventoryGroup=2
    GroupOffset=5
    Weight=4.000000
    bModeZeroCanDryFire=True
    SellValue=300

    PlayerIronSightFOV=65
    ZoomTime=0.25
    FastZoomOutTime=0.2
    bHasAimingMode=True
	bShowAltAmmoChamber=True
	
	bAutoAltReloadOnEmpty=True
	WeaponInertiaADSScale=0.02
	
	HudImage=Texture'BWKF_WD001_Wilson_T.Icons.MedIcon_Wilson41DB_Unselected'
    SelectedHudImage=Texture'BWKF_WD001_Wilson_T.Icons.MedIcon_Wilson41DB_Selected'
	TraderInfoTexture=Texture'BWKF_WD001_Wilson_T.Icons.MedIcon_Wilson41DB'
	AltAmmoIcon=Texture'BWKF_WD001_Wilson_T.Icons.Hud_ShotgunShell'

    ClipOutSound=(Sound=Sound'BWKF_WD001_Wilson_SN.Wilson.LM-BulletsOut')
    ClipInSound=(Sound=Sound'BWKF_WD001_Wilson_SN.Wilson.LM-BulletsIn')
	CockSound=(Sound=Sound'BWKF_WD001_Wilson_SN.Wilson.LM-Cock')
	SlideInSound=(Sound=Sound'BWKF_WD001_Wilson_SN.Wilson.LM-Close')
	SlideOutSound=(Sound=Sound'BWKF_WD001_Wilson_SN.Wilson.LM-Open')
	
	ClipOutAltSound=(Sound=Sound'BWKF_WD001_Wilson_SN.Wilson.LM-ShellOut')
	ClipInAltSound=(Sound=Sound'BWKF_WD001_Wilson_SN.Wilson.LM-ShellIn')

    PlayerViewOffset=(X=7.000000,Y=12.000000,Z=-7.000000)
    SelectSoundRef="BWKF_WD001_M806_SN.M806Pullout"
    PulloutSound=(Sound=Sound'BWKF_WD001_M806_SN.M806Pullout',Volume=1.000000,Radius=24.000000,Slot=SLOT_Interact,Pitch=1.000000,bAtten=True)
    PutAwaySound=(Sound=Sound'BWKF_WD001_M806_SN.M806Putaway',Volume=1.000000,Radius=24.000000,Slot=SLOT_Interact,Pitch=1.000000,bAtten=True)
    SightFXClass=Class'BW_WD001_KF.Weapon_Wilson41_SightLEDs'
    SightFXBone="Front"
	
	//Camo Index
	CamoClasses(1)=Class'BW_WD001_KF.Weapon_Wilson41_CamoRust'
	CamoWeights(1)=50
	CamoClasses(2)=Class'BW_WD001_KF.Weapon_Wilson41_CamoBlue'
	CamoWeights(2)=50
	CamoClasses(3)=Class'BW_WD001_KF.Weapon_Wilson41_CamoChrome'
	CamoWeights(3)=25
	CamoClasses(4)=Class'BW_WD001_KF.Weapon_Wilson41_CamoGold'
	CamoWeights(4)=5
}