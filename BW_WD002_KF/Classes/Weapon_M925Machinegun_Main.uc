class Weapon_M925Machinegun_Main extends BallisticMachinegun;


//=============================================================================
// DEFAULT PROPERTIES
//=============================================================================

defaultproperties
{
    FireModeClass(0)=Class'BW_WD002_KF.Weapon_M925Machinegun_PrimaryFire'
    FireModeClass(1)=Class'KFMod.NoFire'
    MeleeFireClass=Class'BW_WD002_KF.Weapon_M925Machinegun_MeleeFire'
    PickupClass=Class'BW_WD002_KF.Weapon_M925Machinegun_Pickup'
    AttachmentClass=Class'BW_WD002_KF.Weapon_M925Machinegun_Attachment'

	SelectSoundRef="BWKF_59M_SN.UZI.UZI-Pullout"
    PulloutSound=(Sound=Sound'BWKF_59M_SN.UZI.UZI-Pullout',Volume=1.000000,Radius=24.000000,Slot=SLOT_Interact,Pitch=1.000000,bAtten=True)
    PutAwaySound=(Sound=Sound'BWKF_59M_SN.UZI.UZI-Putaway',Volume=1.000000,Radius=24.000000,Slot=SLOT_Interact,Pitch=1.000000,bAtten=True)
	CockSound=(Sound=Sound'BWKF_59M_SN.UZI.UZI-Cock')
    ClipOutSound=(Sound=Sound'BWKF_59M_SN.UZI.UZI-ClipOut')
    ClipInSound=(Sound=Sound'BWKF_59M_SN.UZI.UZI-ClipIn')
	
	WeaponReloadAnim=Reload_Single9mm
    ItemName="M925 Machinegun"
	Description="The M925 was used during the late stages of the first Human-Skrith war when ballistic weapons first came back into large scale usage. The heavy calibre M925 was extremely effective against the Skrith and their allies and became known as the 'Monster' because it was the first weapon that the Skrith truly feared. Although it has a slower rate of fire than the M353, the 'Monster' has a much heavier bullet and can cause much more damage to an enemy soldier or vehicle in a single shot. It was also used extensively during the 'Wasteland Siege', to hose down thousands of Krao, and proved to be very effective at destroying the alien transport ships, as they were landing."

    MagCapacity=50

    Mesh=Mesh'BWKF_M925_A.M925_FP_Mesh'

	WeaponModes(0)=(ModeName="Semi",ModeID="WM_SemiAuto",Value=1.000000,bUnavailable=True)
	WeaponModes(1)=(ModeName="Burst",ModeID="WM_Burst",Value=3.000000,bUnavailable=True)
	WeaponModes(2)=(ModeName="Auto",ModeID="WM_FullAuto")
	CurrentWeaponMode=2

    Priority=4
    InventoryGroup=3
    GroupOffset=1
    Weight=10.000000
    bModeZeroCanDryFire=True
    SellValue=400
	bPlusOne=True

    PlayerIronSightFOV=65
    ZoomTime=0.25
    FastZoomOutTime=0.2
    bHasAimingMode=True

	HudImage=Texture'BWKF_M925_T.Icons.MedIcon_M925_Unselected'
    SelectedHudImage=Texture'BWKF_M925_T.Icons.MedIcon_M925_Selected'
	TraderInfoTexture=Texture'BWKF_M925_T.Icons.MedIcon_M925'

    PlayerViewOffset=(X=-5.000000,Y=10.000000,Z=-8.000000)
	DrawScale=0.3
    //SightFXClass=Class'BW_WD002_KF.Weapon_59MachinePistol_SightLEDs'
    //SightFXBone="tip"
}