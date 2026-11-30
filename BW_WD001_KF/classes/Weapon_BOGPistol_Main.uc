class Weapon_BOGPistol_Main extends BallisticShotgun;

var bool bBOGReloadAnimFinished;
var bool bChangingFireMode;
var bool bFireAnimPlaying;
var bool bFireModeReloading;

var bool bServerBOGClipInReady;
var float ServerBOGClipInTime;
var() float ServerClipInDelay;
var bool bServerBOGFireModeClipInPending;

var bool bFireModeResumePending;

replication
{
    reliable if (Role == ROLE_Authority)
        ClientSetDefaultFireMode;
}

//=============================================================================
// SERVER FIRE
//=============================================================================

function ServerStopFire(byte Mode)
{
	local bool bWasLoaded;

	bWasLoaded = MagAmmoRemaining > 0;

	Super(KFWeapon).ServerStopFire(Mode);

	if (MagCapacity == 1 && !bWasLoaded)
		MagAmmoRemaining = 0;
}

simulated function PlayIdle()
{
	if (bAimingRifle)
	{
		if (MagAmmoRemaining > 0)
			PlayAnim('SightIdle', IdleAnimRate, 0.0);
		else
			PlayAnim('SightIdleOpen', IdleAnimRate, 0.0);
	}
	else
	{
		if (MagAmmoRemaining > 0)
			PlayAnim('Idle', IdleAnimRate, 0.0);
		else
			PlayAnim('IdleOpen', IdleAnimRate, 0.0);
	}
}

exec function ReloadMeNow()
{
	if (MeleeState == MS_Held || MeleeState == MS_Pending || MeleeState == MS_Strike || MeleeState == MS_StrikePending)
		return;

	if (bChangingFireMode)
		return;

	if (IsActionLocked())
		return;

	if (!AllowReload())
		return;

	bFireAnimPlaying = false;
	bReloadCancelRequested = false;
	bReloadResumePending = false;
	bBallisticClipOut = false;
	BallisticReloadStage = 0;
	bBallisticReload = true;
	bIsReloading = true;
	ReloadTimer = Level.TimeSeconds;
	
	if (Role == ROLE_Authority)
	{
		bServerBOGClipInReady = false;
		ServerBOGClipInTime = Level.TimeSeconds + ServerClipInDelay;
	}

	ClientReload();
	Instigator.SetAnimAction(WeaponReloadAnim);
}

simulated function Notify_NoClipIn()
{
    local name AnimName;
    local float AnimFrame, AnimRate;

    GetAnimParams(0, AnimName, AnimFrame, AnimRate);

    if (bReloadResumePlaying && AnimName == 'ChangeFireModeResume')
    {
        bReloadResumePlaying = false;
        bChangingFireMode = false;
        bFireModeReloading = false;
        bFireAnimPlaying = false;
        bBallisticClipOut = false;
        bBallisticReloadClipIn = false;
        bBallisticReload = false;
        bReloadResumePending = false;
        BallisticReloadStage = 0;

        class'BUtil'.static.PlayFullSound(self, ClipInSound, true);
        return;
    }

    bBallisticClipOut = false;
    bReloadResumePending = false;
    bBallisticReloadClipIn = false;
    bBallisticReload = false;
    BallisticReloadStage = 0;

    class'BUtil'.static.PlayFullSound(self, ClipInSound, true);
}

simulated function Notify_ClipIn()
{
    local name AnimName;
    local float AnimFrame, AnimRate;

    GetAnimParams(0, AnimName, AnimFrame, AnimRate);

    if (bReloadResumePlaying && AnimName == 'ReloadResume')
    {
        bIsReloading = true;
        bBallisticReload = true;

        if (Role == ROLE_Authority)
            bServerBOGClipInReady = true;

        Super.Notify_ClipIn();

        class'BUtil'.static.PlayFullSound(self, ClipInSound, true);
        return;
    }

    if (bFireModeReloading)
    {
        bBallisticClipOut = false;
        bReloadResumePending = false;
        bBallisticReloadClipIn = false;
        bBallisticReload = false;
        BallisticReloadStage = 0;

        UpdateMagCapacity(Instigator.PlayerReplicationInfo);

        if (MagAmmoRemaining <= 0)
		{
			if (Role == ROLE_Authority)
			{
				bServerBOGFireModeClipInPending = false;
				AddReloadedAmmo();
			}
		}

        class'BUtil'.static.PlayFullSound(self, ClipInSound, true);
        return;
    }

    if (bChangingFireMode)
    {
        class'BUtil'.static.PlayFullSound(self, ClipInSound, true);
        return;
    }

    if (!bIsReloading)
    {
        class'BUtil'.static.PlayFullSound(self, ClipInSound, true);
        return;
    }

    Super.Notify_ClipIn();
}

simulated function Notify_ClipOut()
{
    if (bFireModeReloading || bChangingFireMode)
    {
        class'BUtil'.static.PlayFullSound(self, ClipOutSound, true);
        return;
    }

    Super.Notify_ClipOut();
}

function ServerClipIn()
{
    if (Role != ROLE_Authority)
        return;

    if (!bIsReloading)
        return;

    if (!bServerBOGClipInReady)
        return;

    if (MagAmmoRemaining >= MagCapacity)
    {
        bServerBOGClipInReady = false;

        bBallisticReload = false;
        bReloadEffectDone = false;
        bReloadResumePending = false;
        bIsReloading = false;
        BallisticReloadStage = 0;
        return;
    }

    UpdateMagCapacity(Instigator.PlayerReplicationInfo);

    if (AmmoAmount(0) >= MagCapacity)
        MagAmmoRemaining = MagCapacity;
    else
        MagAmmoRemaining = AmmoAmount(0);

    if (MagAmmoRemaining > MagCapacity)
        MagAmmoRemaining = MagCapacity;

    // Match BallisticWeapon.ServerClipIn() cleanup.
    bServerBOGClipInReady = false;
    bBallisticReload = false;
    bReloadEffectDone = false;
    bReloadResumePending = false;
    bIsReloading = false;
    BallisticReloadStage = 0;
}

simulated function WeaponTick(float DeltaTime)
{
	Super.WeaponTick(DeltaTime);

	if (Role == ROLE_Authority && bIsReloading && !bServerBOGClipInReady &&
		Level.TimeSeconds >= ServerBOGClipInTime)
		bServerBOGClipInReady = true;
		
	if (Role == ROLE_Authority && bServerBOGFireModeClipInPending &&
		Level.TimeSeconds >= ServerBOGClipInTime)
	{
		bServerBOGFireModeClipInPending = false;

		UpdateMagCapacity(Instigator.PlayerReplicationInfo);

		if (MagAmmoRemaining <= 0)
		{
			AddReloadedAmmo();
		}

		bChangingFireMode = false;
		bFireModeReloading = false;
		bFireAnimPlaying = false;

		bBallisticClipOut = false;
		bBallisticReloadClipIn = false;
		bBallisticReload = false;
		bReloadResumePending = false;
		BallisticReloadStage = 0;
	}
}

simulated function AnimEnd(int Channel)
{
    local name AnimName;
    local float AnimFrame, AnimRate;
    local int Mode;

    GetAnimParams(Channel, AnimName, AnimFrame, AnimRate);

    if (Channel == 0)
    {
        if (bFireAnimPlaying && AnimName == 'Fire')
        {
            bFireAnimPlaying = false;
        }

        if (bReloadResumePlaying && AnimName == 'ChangeFireModeResume')
        {
            bReloadResumePlaying = false;
            bChangingFireMode = false;
            bFireModeReloading = false;
            bFireAnimPlaying = false;
            bBallisticClipOut = false;
            bBallisticReloadClipIn = false;
            bBallisticReload = false;
            bReloadResumePending = false;
            BallisticReloadStage = 0;
        }

        // Bug 4: Clear fire-mode reload state when its animation ends.
        if (bFireModeReloading && AnimName == 'Reload')
        {
            bChangingFireMode = false;
            bFireModeReloading = false;
            bFireAnimPlaying = false;
            bBallisticClipOut = false;
            bBallisticReloadClipIn = false;
            bBallisticReload = false;
            bReloadResumePending = false;
            BallisticReloadStage = 0;
        }

        // Complete bring-up when ChangeFireModeResume finishes.
        if (AnimName == 'ChangeFireModeResume' && ClientState == WS_BringUp)
        {
            bReloadResumePlaying = false;
            bChangingFireMode = false;
            bFireModeReloading = false;
            bFireAnimPlaying = false;
            bBallisticClipOut = false;
            bBallisticReloadClipIn = false;
            bBallisticReload = false;
            bReloadResumePending = false;
            BallisticReloadStage = 0;

            for (Mode = 0; Mode < NUM_FIRE_MODES; Mode++)
                FireMode[Mode].InitEffects();

            PlayIdle();
            ClientState = WS_ReadyToFire;
            return;
        }

        if (bChangingFireMode && AnimName == 'ChangeFireMode')
        {
            bChangingFireMode = false;
            PlayIdle();
            return;
        }

        if (bReloadResumePlaying && AnimName == 'ReloadResume')
        {
            bReloadResumePlaying = false;
            bFireAnimPlaying = false;
            bFireModeReloading = false;
            bChangingFireMode = false;
            bReloadResumePending = false;
        }

        if (bFireAnimPlaying && AnimName == 'ReloadAnim')
        {
            bFireAnimPlaying = false;
            bFireModeReloading = false;
            bChangingFireMode = false;
            ActuallyFinishReloading();
        }
    }

    Super.AnimEnd(Channel);
}

simulated function Notify_ChangeFireMode()
{
	switch (CurrentWeaponMode)
	{
		case 0:
			Skins[3] = Material(DynamicLoadObject("BWKF_BOGP_T.Weapon.BOGP_Main", class'Material'));
			break;

		case 1:
			Skins[3] = Material(DynamicLoadObject("BWKF_BOGP_T.Weapon.BOGP_Flame", class'Material'));
			break;

		case 2:
			Skins[3] = Material(DynamicLoadObject("BWKF_BOGP_T.Weapon.BOGP_Medic", class'Material'));
			break;
	}
}

simulated function ClientSetDefaultFireMode(byte NewMode)
{
    if (NewMode >= WeaponModes.Length)
        return;

    CurrentWeaponMode = NewMode;

    if (FireMode[0] != None)
    {
        if (BallisticInstantFire(FireMode[0]) != None)
            BallisticInstantFire(FireMode[0]).SwitchWeaponMode(CurrentWeaponMode);
        else if (BallisticShotgunFire(FireMode[0]) != None)
            BallisticShotgunFire(FireMode[0]).SwitchWeaponMode(CurrentWeaponMode);
    }

    CheckBurstMode();
}

simulated function ClientSwitchWeaponMode(byte NewMode)
{
	if (bIsReloading)
		return;

	Super.ClientSwitchWeaponMode(NewMode);

	if (bAimingRifle)
	{
		ZoomOut(true);

		if (Role < ROLE_Authority)
			ServerZoomOut(false);
	}

	if (MagAmmoRemaining > 0)
	{
		if (HasAnim('ChangeFireMode'))
		{
			bChangingFireMode = true;
			bFireModeReloading = false;
			PlayAnim('ChangeFireMode', 1.0, 0.0);
		}
	}
	else
	{
		if (HasAnim(ReloadAnim))
		{
			bChangingFireMode = true;
			bFireModeReloading = true;
			bIsReloading = false;

			if (Role == ROLE_Authority)
			{
				bServerBOGFireModeClipInPending = true;
				ServerBOGClipInTime = Level.TimeSeconds + ServerClipInDelay;
			}

			PlayAnim(ReloadAnim, 1.0, 0.0);
		}
	}
}

function ServerSwitchWeaponMode(byte NewMode)
{
    Super.ServerSwitchWeaponMode(NewMode);

    if (Role == ROLE_Authority && MagAmmoRemaining <= 0 && !bIsReloading)
    {
        bChangingFireMode = true;
        bFireModeReloading = true;
        bServerBOGFireModeClipInPending = true;
        ServerBOGClipInTime = Level.TimeSeconds + ServerClipInDelay;
    }
}

simulated function ZoomIn(bool bClient)
{
	if (bChangingFireMode)
		return;

	Super.ZoomIn(bClient);
}

simulated exec function SwitchWeaponMode(optional byte ModeNum)
{	
	if (bChangingFireMode)
		return;

	if (bFireAnimPlaying)
		return;

	if (bIsReloading)
		return;

	if (MeleeState == MS_Held || MeleeState == MS_Pending || MeleeState == MS_Strike || MeleeState == MS_StrikePending)
		return;

	Super.SwitchWeaponMode(ModeNum);
}

simulated function MeleeHoldImpl()
{
	if (bChangingFireMode)
		return;

	Super.MeleeHoldImpl();
}

simulated function BringUp(optional Weapon PrevWeapon)
{
    local name SavedReloadResumeAnimation;
    local name ResumeAnim;

    if (MagAmmoRemaining > 0)
        SelectAnim = 'Pullout';
    else
        SelectAnim = 'PulloutOpen';

    if (bFireModeResumePending)
    {
        if (MagAmmoRemaining > 0)
            ResumeAnim = 'ChangeFireModeResume';
        else
            ResumeAnim = 'ReloadResume';

        if (HasAnim(ResumeAnim))
        {
            SavedReloadResumeAnimation = WeaponReloadResumeAnimation;
            WeaponReloadResumeAnimation = ResumeAnim;

            bReloadResumePending = true;
            bChangingFireMode = true;
            bFireModeResumePending = false;

            Super.BringUp(PrevWeapon);

            WeaponReloadResumeAnimation = SavedReloadResumeAnimation;
            return;
        }
    }

    bFireModeResumePending = false;
    Super.BringUp(PrevWeapon);
}

simulated function bool PutDown()
{
    if (bChangingFireMode)
    {
        bFireModeResumePending = true;
        bReloadResumePending = false;
        bBallisticClipOut = false;
        bBallisticReloadClipIn = false;
        bBallisticReload = false;
        bIsReloading = false;
        bFireModeReloading = false;
        BallisticReloadStage = 0;
    }

    if (MagAmmoRemaining > 0)
        PutDownAnim = 'Putaway';
    else
        PutDownAnim = 'PutawayOpen';

    return Super.PutDown();
}

function GiveTo(Pawn Other, optional Pickup Pickup)
{
	local Weapon_BOGPistol_Pickup BOGPPickup;

	Super.GiveTo(Other, Pickup);

	if (Role != ROLE_Authority)
		return;

	BOGPPickup = Weapon_BOGPistol_Pickup(Pickup);

	if (BOGPPickup != None && Pickup.bDropped && BOGPPickup.bHasSavedWeaponMode)
	{
		CurrentWeaponMode = BOGPPickup.SavedWeaponMode;

		switch (CurrentWeaponMode)
		{
			case 0:
				Skins[2] = Material(DynamicLoadObject("BWKF_BOGP_T.Weapon.BOGP_Main", class'Material'));
				Skins[3] = Material(DynamicLoadObject("BWKF_BOGP_T.Weapon.BOGP_Main", class'Material'));
				break;

			case 1:
				Skins[2] = Material(DynamicLoadObject("BWKF_BOGP_T.Weapon.BOGP_Flame", class'Material'));
				Skins[3] = Material(DynamicLoadObject("BWKF_BOGP_T.Weapon.BOGP_Flame", class'Material'));
				break;

			case 2:
				Skins[2] = Material(DynamicLoadObject("BWKF_BOGP_T.Weapon.BOGP_Medic", class'Material'));
				Skins[3] = Material(DynamicLoadObject("BWKF_BOGP_T.Weapon.BOGP_Medic", class'Material'));
				break;
		}

		if (FireMode[0] != None)
		{
			if (BallisticInstantFire(FireMode[0]) != None)
				BallisticInstantFire(FireMode[0]).SwitchWeaponMode(CurrentWeaponMode);
			else if (BallisticShotgunFire(FireMode[0]) != None)
				BallisticShotgunFire(FireMode[0]).SwitchWeaponMode(CurrentWeaponMode);
		}

		CheckBurstMode();
	}
	else
	{
		SetDefaultFireMode();
	}
}

function SetDefaultFireMode()
{
	local KFPlayerReplicationInfo KFPRI;
	local byte NewMode;

	KFPRI = KFPlayerReplicationInfo(Instigator.PlayerReplicationInfo);

	if (KFPRI == None)
		return;

	if (KFPRI.ClientVeteranSkill == class'KFVetFieldMedic')
		NewMode = 2;
	else if (KFPRI.ClientVeteranSkill == class'KFVetFirebug')
		NewMode = 1;
	else
		NewMode = 0;

	CurrentWeaponMode = NewMode;

	switch (CurrentWeaponMode)
	{
		case 0:
			Skins[2] = Material(DynamicLoadObject("BWKF_BOGP_T.Weapon.BOGP_Main", class'Material'));
			break;

		case 1:
			Skins[2] = Material(DynamicLoadObject("BWKF_BOGP_T.Weapon.BOGP_Flame", class'Material'));
			break;

		case 2:
			Skins[2] = Material(DynamicLoadObject("BWKF_BOGP_T.Weapon.BOGP_Medic", class'Material'));
			break;
	}

	if (FireMode[0] != None)
	{
		if (BallisticInstantFire(FireMode[0]) != None)
			BallisticInstantFire(FireMode[0]).SwitchWeaponMode(CurrentWeaponMode);
		else if (BallisticShotgunFire(FireMode[0]) != None)
			BallisticShotgunFire(FireMode[0]).SwitchWeaponMode(CurrentWeaponMode);
	}

	CheckBurstMode();
	
	if (Role == ROLE_Authority)
		ClientSetDefaultFireMode(CurrentWeaponMode);
}

function float GetAIRating()
{
	local AIController B;

	B = AIController(Instigator.Controller);
	if ( (B == None) || (B.Enemy == None) )
		return AIRating;

	return (AIRating + 0.0003 * FClamp(1500 - VSize(B.Enemy.Location - Instigator.Location),0,1000));
}

function byte BestMode()
{
	return 0;
}

function bool RecommendRangedAttack()
{
	return true;
}

//TODO: LONG ranged?
function bool RecommendLongRangedAttack()
{
	return true;
}

function float SuggestAttackStyle()
{
	return -1.0;
}

defaultproperties
{
    FireModeClass(0)=Class'BW_WD001_KF.Weapon_BOGPistol_PrimaryFire'
    FireModeClass(1)=Class'KFMod.NoFire'
    MeleeFireClass=Class'BW_WD001_KF.Weapon_BOGPistol_MeleeFire'
    PickupClass=Class'BW_WD001_KF.Weapon_BOGPistol_Pickup'
    AttachmentClass=Class'BW_WD001_KF.Weapon_BOGPistol_Attachment'
	
	ClipOutSound=(Sound=Sound'BWKF_BOGP_SN.BOGP_GrenOut')
    ClipInSound=(Sound=Sound'BWKF_BOGP_SN.BOGP_GrenLoad')
    ClipHitSound=(Sound=Sound'BWKF_BOGP_SN.BOGP_Close')
	SlideInSound=(Sound=Sound'BWKF_BOGP_SN.BOGP_Cock')
	SlideOutSound=(Sound=Sound'BWKF_BOGP_SN.BOGP_Open')
	
	WeaponReloadAnim=Reload_Crossbow
	ItemName="BORT-85 Grenade Pistol"
	Description="BORT-85 Break Open Grenade Pistol||Manufacturer: NDTR Industries|Primary: Launch Grenade / Shot|Secondary: Switch Grenade type||The need for a simple and easy to use grenade launcher arose towards the end of the first war, especially in the large industrial zones of various Outworld colonies. Skrith favoured these areas, as they were perfect for the aliens which prefered to be hidden and strike with surprise. The simple design had several benefits, as it was relatively compact, and could fire many different types of ammunition."
    Mesh=Mesh'BWKF_BOGP_A.BOGP_FP_Mesh'
    MagCapacity=1
    SelectForce="SwitchToAssaultRifle"
    AIRating=0.650000
    CurrentRating=0.650000
    Priority=210
    InventoryGroup=2
    GroupOffset=5
    BobDamping=6.000000
    LightType=LT_None
    LightBrightness=0.000000
    LightRadius=0.000000
    AmbientGlow=0
    ZoomInRotation=(Pitch=-910,Yaw=0,Roll=2910)
    bHasAimingMode=true
	bModeZeroCanDryFire=True
	Weight=4.000000
	
	WeaponInertiaADSScale=0.01
	
	WeaponModes(0)=(ModeName="Grenade",ModeID="WM_SemiAuto",Value=1.000000)
    WeaponModes(1)=(ModeName="Flare",ModeID="WM_SemiAuto",Value=1.000000)
    WeaponModes(2)=(ModeName="Medical Aerosol",ModeID="WM_SemiAuto",Value=1.000000)
	CurrentWeaponMode=0
	
	ServerClipInDelay=1.0
	
	HudImage=Texture'BWKF_BOGP_T.Icons.MedIcon_BOGP_Unselected'
    SelectedHudImage=Texture'BWKF_BOGP_T.Icons.MedIcon_BOGP_Selected'
	TraderInfoTexture=Texture'BWKF_BOGP_T.Icons.MedIcon_BOGP'
	
	bHoldToReload=False
	PlayerViewOffset=(X=2.000000,Y=11.000000,Z=-7.000000)
    SelectSoundRef="BWKF_M806_SN.M806Pullout"
	PulloutSound=(Sound=Sound'BWKF_M806_SN.M806Pullout',Volume=1.000000,Radius=24.000000,Slot=SLOT_Interact,Pitch=1.000000,bAtten=True)
    PutAwaySound=(Sound=Sound'BWKF_M806_SN.M806Putaway',Volume=1.000000,Radius=24.000000,Slot=SLOT_Interact,Pitch=1.000000,bAtten=True)
	SightFXClass=Class'BW_WD001_KF.Weapon_BOGPistol_SightLEDs'
    SightFXBone="GrenadePistolBarrel"
}