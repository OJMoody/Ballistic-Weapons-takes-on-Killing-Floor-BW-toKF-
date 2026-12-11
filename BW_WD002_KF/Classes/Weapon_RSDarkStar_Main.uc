class Weapon_RSDarkStar_Main extends BallisticWeapon;

var bool bSightFXScaled;

simulated function BringUp(optional Weapon PrevWeapon)
{
    if (SightFX == None)
        bSightFXScaled = false;

    Super.BringUp(PrevWeapon);

    if (SightFX != None && !bSightFXScaled)
    {
        class'BallisticEmitter'.static.ScaleEmitter(Emitter(SightFX), 0.3);
        bSightFXScaled = true;
    }
}

//=============================================================================
// DEFAULT PROPERTIES
//=============================================================================

defaultproperties
{
	FireModeClass(0)=Class'BW_WD002_KF.Weapon_RSDarkStar_PrimaryFire'
    FireModeClass(1)=Class'KFMod.NoFire'
    MeleeFireClass=Class'BW_WD002_KF.Weapon_RSDarkStar_MeleeFire'
    PickupClass=Class'BW_WD002_KF.Weapon_RSDarkStar_Pickup'
    AttachmentClass=Class'BW_WD002_KF.Weapon_RSDarkStar_Attachment'

	SelectSoundRef="BWKF_M925_SN.M925.M925-Pullout"
    PulloutSound=(Sound=Sound'BWKF_M925_SN.M925.M925-Pullout',Volume=1.000000,Radius=24.000000,Slot=SLOT_Interact,Pitch=1.000000,bAtten=True)
    PutAwaySound=(Sound=Sound'BWKF_M925_SN.M925.M925-Putaway',Volume=1.000000,Radius=24.000000,Slot=SLOT_Interact,Pitch=1.000000,bAtten=True)
	CockSound=(Sound=Sound'BWKF_M925_SN.M925.M925-Cock')
    ClipOutSound=(Sound=Sound'BWKF_M925_SN.M925.M925-ShellOut')
    ClipInSound=(Sound=Sound'BWKF_M925_SN.M925.M925-ShellIn')
	
	WeaponReloadAnim=Reload_Flamethrower
    ItemName="Dark Star"
	Description="Towards the end of the first war, the UTC launched a fierce assault on the substantial Skrith facility set up just outside the rim of the large crater in secter-547b on a distant outworld planet. The skrith facility appeared to be a kind of temple combined with a mine where extensive excavations had been taking place. Deep below the temple, the UTC discovered ruins of an ancient alien city. In the deepest recesses of the Skrith excavation, they found a very strange artifact in the middle of being extracted from solid, fused stone. The artifact was then fully extracted and analysed by UTC scientists. Is was made of an incredibly strong material and, judging by its design, it seemed to be an ancient alien weapon. Despite countless tests, they failed to access the device's internal mechanisms or gain any further useful information."

    MagCapacity=60

    Mesh=Mesh'BWKF_RSDS_A.DarkStar_FP_Mesh'

	WeaponModes(0)=(ModeName="Slow Bolts",ModeID="WM_FullAuto")
	WeaponModes(1)=(ModeName="Rapid Bolts",ModeID="WM_FullAuto")
	WeaponModes(2)=(ModeName="Fire Bomb",ModeID="WM_FullAuto")
	CurrentWeaponMode=0

    Priority=4
    InventoryGroup=4
    GroupOffset=1
    Weight=10.000000
    bModeZeroCanDryFire=True
    SellValue=400

    PlayerIronSightFOV=65
    ZoomTime=0.6
    FastZoomOutTime=0.3
    bHasAimingMode=True
	WeaponInertiaADSScale=0.005

	HudImage=Texture'BWKF_RSDS_T.Icons.MedIcon_DarkStar_Unselected'
    SelectedHudImage=Texture'BWKF_RSDS_T.Icons.MedIcon_DarkStar_Selected'
	TraderInfoTexture=Texture'BWKF_RSDS_T.Icons.MedIcon_DarkStar'

    PlayerViewOffset=(X=8.000000,Y=5.000000,Z=-5.000000)
	DrawScale=0.3
    SightFXClass=Class'BW_WD002_KF.Weapon_RSDarkStar_CoverGlow'
    SightFXBone="Crystal"
	
	bIsTier2Weapon=True
}