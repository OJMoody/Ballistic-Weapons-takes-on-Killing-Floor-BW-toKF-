class Weapon_M925Machinegun_Main extends BallisticMachinegun;

simulated function PlayReloadFinish()
{
    local float AnimRate;

    AnimRate = MachinegunReloadAnimRate;
    if (AnimRate <= 0.0)
        AnimRate = ReloadAnimRate;

    if (AmmoAmount(0) < BeltLength + 1)
    {
        bNoBox = true;
        SetBoneScale(1, 0.0, BoxBone);

        if (MagAmmoRemaining < 1)
            PlayAnim('ReloadFinishFewCock', AnimRate, , 0.0);
        else
            PlayAnim('ReloadFinishFew', AnimRate, , 0.0);
    }
    else
    {
        SetBoxVisibility();

        if (MagAmmoRemaining < 1)
            PlayAnim('ReloadFinishCock', AnimRate, , 0.0);
        else
            PlayAnim('ReloadFinish', AnimRate, , 0.0);
    }

    SetBeltVisibility(AmmoAmount(0) + 1);
}

simulated function PlayMachinegunReloadResume()
{
    local float AnimRate;
    local name ResumeAnim;

    AnimRate = MachinegunReloadAnimRate;
    if (AnimRate <= 0.0)
        AnimRate = ReloadAnimRate;

    ResumeAnim = GetMachinegunReloadResumeAnimation();

    WeaponReloadResumeAnimation = ResumeAnim;
    WeaponReloadResumeAnimation2 = ResumeAnim;

    if (ResumeAnim == 'ReloadResumeFinishFew' || ResumeAnim == 'ReloadResumeFinishFewCock')
    {
        bNoBox = true;
        SetBoneScale(1, 0.0, BoxBone);
    }
    else
        SetBoxVisibility();

    SetBeltVisibility(AmmoAmount(0) + 1);

    bReloadResumePlaying = true;
    PlayAnim(ResumeAnim, AnimRate, , 0.0);
}

simulated function name GetMachinegunReloadResumeAnimation()
{
    if (AmmoAmount(0) < BeltLength + 1)
    {
        if (MagAmmoRemaining < 1)
            return 'ReloadResumeFinishFewCock';

        return 'ReloadResumeFinishFew';
    }

    if (MagAmmoRemaining < 1)
        return 'ReloadResumeFinishCock';

    return 'ReloadResumeFinish';
}


//=============================================================================
// DEFAULT PROPERTIES
//=============================================================================

defaultproperties
{
    BeltLength=8
	BoxOnSound=(Sound=Sound'BWKF_WD002_M925_SN.M925.M925-BoxOn')
	BoxOffSound=(Sound=Sound'BWKF_WD002_M925_SN.M925.M925-BoxOff')
	FlapUpSound=(Sound=Sound'BWKF_WD002_M925_SN.M925.M925-LeverUp')
	FlapDownSound=(Sound=Sound'BWKF_WD002_M925_SN.M925.M925-LeverDown')
	
	FireModeClass(0)=Class'BW_WD002_KF.Weapon_M925Machinegun_PrimaryFire'
    FireModeClass(1)=Class'KFMod.NoFire'
    MeleeFireClass=Class'BW_WD002_KF.Weapon_M925Machinegun_MeleeFire'
    PickupClass=Class'BW_WD002_KF.Weapon_M925Machinegun_Pickup'
    AttachmentClass=Class'BW_WD002_KF.Weapon_M925Machinegun_Attachment'

	SelectSoundRef="BWKF_WD002_M925_SN.M925.M925-Pullout"
    PulloutSound=(Sound=Sound'BWKF_WD002_M925_SN.M925.M925-Pullout',Volume=1.000000,Radius=24.000000,Slot=SLOT_Interact,Pitch=1.000000,bAtten=True)
    PutAwaySound=(Sound=Sound'BWKF_WD002_M925_SN.M925.M925-Putaway',Volume=1.000000,Radius=24.000000,Slot=SLOT_Interact,Pitch=1.000000,bAtten=True)
	CockSound=(Sound=Sound'BWKF_WD002_M925_SN.M925.M925-Cock')
    ClipOutSound=(Sound=Sound'BWKF_WD002_M925_SN.M925.M925-ShellOut')
    ClipInSound=(Sound=Sound'BWKF_WD002_M925_SN.M925.M925-ShellIn')
	
	WeaponReloadAnim=Reload_Flamethrower
    ItemName="M925 Machinegun"
	Description="The M925 was used during the late stages of the first Human-Skrith war when ballistic weapons first came back into large scale usage. The heavy calibre M925 was extremely effective against the Skrith and their allies and became known as the 'Monster' because it was the first weapon that the Skrith truly feared. Although it has a slower rate of fire than the M353, the 'Monster' has a much heavier bullet and can cause much more damage to an enemy soldier or vehicle in a single shot. It was also used extensively during the 'Wasteland Siege', to hose down thousands of Krao, and proved to be very effective at destroying the alien transport ships, as they were landing."

    MagCapacity=50

    Mesh=Mesh'BWKF_WD002_M925_A.M925_FP_Mesh'

	WeaponModes(0)=(ModeName="Semi",ModeID="WM_SemiAuto",Value=1.000000,bUnavailable=True)
	WeaponModes(1)=(ModeName="2-Round Burst",ModeID="WM_Burst",Value=2.000000)
	WeaponModes(2)=(ModeName="Auto",ModeID="WM_FullAuto")
	CurrentWeaponMode=2

    Priority=10
    InventoryGroup=4
    GroupOffset=2
    Weight=10.000000
    bModeZeroCanDryFire=True
    SellValue=400
	bPlusOne=True

    PlayerIronSightFOV=65
    ZoomTime=0.6
    FastZoomOutTime=0.3
    bHasAimingMode=True
	WeaponInertiaADSScale=0.005

	HudImage=Texture'BWKF_WD002_M925_T.Icons.MedIcon_M925_Unselected'
    SelectedHudImage=Texture'BWKF_WD002_M925_T.Icons.MedIcon_M925_Selected'
	TraderInfoTexture=Texture'BWKF_WD002_M925_T.Icons.MedIcon_M925'

    PlayerViewOffset=(X=-5.000000,Y=10.000000,Z=-8.000000)
	DrawScale=0.3
    SightFXClass=Class'BW_WD002_KF.Weapon_M925Machinegun_SightLEDS'
    SightFXBone="tip"
	
	bIsTier2Weapon=True
}