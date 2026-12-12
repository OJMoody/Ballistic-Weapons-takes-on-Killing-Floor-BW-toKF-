class Weapon_RSDarkStar_Main extends BallisticWeapon;

var bool bSightFXScaled;
var() BUtil.FullSound StaffOpenSound;
var() BUtil.FullSound StaffCloseSound;

simulated function Notify_StaffOpen()
{
    class'BUtil'.static.PlayFullSound(self, StaffOpenSound, true);
}

simulated function Notify_StaffClose()
{
    class'BUtil'.static.PlayFullSound(self, StaffCloseSound, true);
}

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

function bool ConsumeAmmo(int Mode, float Load, optional bool bAmountNeededIsMax)
{
    local bool bResult;

    bResult = Super.ConsumeAmmo(Mode, Load, bAmountNeededIsMax);

    if (bResult && Mode == 0 && Load > 1)
        MagAmmoRemaining -= int(Load) - 1;

    return bResult;
}

simulated event Tick(float DT)
{
    Super.Tick(DT);

    if (MeleeFireMode != None)
        Weapon_RSDarkStar_MeleeFire(MeleeFireMode).UpdateChainsaw(DT);
}

//=============================================================================
// DARK STAR CHAINSAW NOTIFIERS
//=============================================================================

simulated function Notify_SwipePointStart()
{
    if (MeleeFireMode != None)
        Weapon_RSDarkStar_MeleeFire(MeleeFireMode).StartChainsawAttack();
}

simulated function Notify_SwipePointEnd()
{
    if (MeleeFireMode != None)
        Weapon_RSDarkStar_MeleeFire(MeleeFireMode).EndChainsawAttack();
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

	SelectSoundRef="BWKF_RSDS_SN.RSDS.Dark-Pullout"
    PulloutSound=(Sound=Sound'BWKF_RSDS_SN.RSDS.Dark-Pullout',Volume=1.000000,Radius=24.000000,Slot=SLOT_Interact,Pitch=1.000000,bAtten=True)
    PutAwaySound=(Sound=Sound'BWKF_RSDS_SN.RSDS.Dark-Putaway',Volume=1.000000,Radius=24.000000,Slot=SLOT_Interact,Pitch=1.000000,bAtten=True)
    ClipOutSound=(Sound=Sound'BWKF_RSDS_SN.RSDS.Dark-GemOut')
    ClipInSound=(Sound=Sound'BWKF_RSDS_SN.RSDS.Dark-GemHit')
    ClipHitSound=(Sound=Sound'BWKF_RSDS_SN.RSDS.Dark-GemIn')
	StaffOpenSound=(Sound=Sound'BWKF_RSDS_SN.RSDS.Dark-Open',Volume=1.000000,Radius=24.000000,Slot=SLOT_Interact,Pitch=1.000000,bAtten=True)
	StaffCloseSound=(Sound=Sound'BWKF_RSDS_SN.RSDS.Dark-Close',Volume=1.000000,Radius=24.000000,Slot=SLOT_Interact,Pitch=1.000000,bAtten=True)
	
	BobDamping=0.2
	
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