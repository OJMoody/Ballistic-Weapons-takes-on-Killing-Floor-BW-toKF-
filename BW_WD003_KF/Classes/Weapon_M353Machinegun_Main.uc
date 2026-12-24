class Weapon_M353Machinegun_Main extends BallisticMachinegun;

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
    BeltLength=11
	BoxOnSound=(Sound=Sound'BWKF_WD003_M353_SN.M353.M353-BoxOn')
	BoxOffSound=(Sound=Sound'BWKF_WD003_M353_SN.M353.M353-BoxOff')
	FlapUpSound=(Sound=Sound'BWKF_WD003_M353_SN.M353.M353-FlapUp')
	FlapDownSound=(Sound=Sound'BWKF_WD003_M353_SN.M353.M353-FlapDown')
	
	FireModeClass(0)=Class'BW_WD003_KF.Weapon_M353Machinegun_PrimaryFire'
    FireModeClass(1)=Class'KFMod.NoFire'
    MeleeFireClass=Class'BW_WD003_KF.Weapon_M353Machinegun_MeleeFire'
    PickupClass=Class'BW_WD003_KF.Weapon_M353Machinegun_Pickup'
    AttachmentClass=Class'BW_WD003_KF.Weapon_M353Machinegun_Attachment'

	SelectSoundRef="BWKF_WD003_M353_SN.M353.M353-Pullout"
    PulloutSound=(Sound=Sound'BWKF_WD003_M353_SN.M353.M353-Pullout',Volume=1.000000,Radius=24.000000,Slot=SLOT_Interact,Pitch=1.000000,bAtten=True)
    PutAwaySound=(Sound=Sound'BWKF_WD003_M353_SN.M353.M353-Putaway',Volume=1.000000,Radius=24.000000,Slot=SLOT_Interact,Pitch=1.000000,bAtten=True)
	CockSound=(Sound=Sound'BWKF_WD003_M353_SN.M353.M353-Cock')
    ClipOutSound=(Sound=Sound'BWKF_WD003_M353_SN.M353.M353-ShellOut')
    ClipInSound=(Sound=Sound'BWKF_WD003_M353_SN.M353.M353-ShellIn')
	
	WeaponReloadAnim=Reload_Flamethrower
    ItemName="M353 'Guardian' Machinegun"
	Description="The M353 'Guardian' Machinegun has seen some of the most brutal battles ever recorded in recent history, and has helped win many of them, the most famous being the bloody 'Wasteland Seige' where 12 million Krao were slaughtered along a 500 mile line of defences. Used primarily as a defensive weapon, the M353's incredible rate of fire can quickly and effectively destroy masses of oncoming foes, especially melee attackers. When the secondary mode is activated, the Guardian becomes much more accurate when the user mounts it on the ground, allowing it to be a very effective defensive weapon. With its high rate of fire and high damage, the M353 becomes very inaccurate after just a few rounds and with its high ammo capacity, comes the difficulty of longer reload times than smaller weapons."
	
    MagCapacity=100

    Mesh=Mesh'BWKF_WD003_M353_A.M353_FP_Mesh'

	WeaponModes(0)=(ModeName="Semi",ModeID="WM_SemiAuto",Value=1.000000,bUnavailable=True)
	WeaponModes(1)=(ModeName="4-Round Burst",ModeID="WM_Burst",Value=4.000000)
	WeaponModes(2)=(ModeName="Auto",ModeID="WM_FullAuto")
	CurrentWeaponMode=2

    Priority=11
    InventoryGroup=4
    GroupOffset=10
    Weight=11.000000
    bModeZeroCanDryFire=True
    SellValue=800
	bPlusOne=True

    PlayerIronSightFOV=65
    ZoomTime=0.6
    FastZoomOutTime=0.3
    bHasAimingMode=True
	WeaponInertiaADSScale=0.005
	BobDamping=0.2

	HudImage=Texture'BWKF_WD003_M353_T.Icons.MedIcon_M353_Unselected'
    SelectedHudImage=Texture'BWKF_WD003_M353_T.Icons.MedIcon_M353_Selected'
	TraderInfoTexture=Texture'BWKF_WD003_M353_T.Icons.MedIcon_M353'

	SightOffset=(X=6.000000)
    PlayerViewOffset=(X=10.000000,Y=6.000000,Z=-8.000000)
	DrawScale=0.3
    SightFXClass=Class'BW_WD003_KF.Weapon_M353Machinegun_SightLEDS'
    SightFXBone="tip"
	
	bIsTier2Weapon=True
}