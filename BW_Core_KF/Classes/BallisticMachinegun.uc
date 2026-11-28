class BallisticMachinegun extends BallisticWeapon abstract;

/*
	ReloadStart:		Open, ClipOut, BoxOff
	ReloadStartFew:		Open, BoxOff, ClipOut
	ReloadStartNone:	Open
	ReloadStartShell:	Open, ClipOut
	ReloadStartBox:		Open, BoxOff
	ReloadFinish:		BoxOn, ClipIn, Close
	ReloadFinishFew:	ClipIn Close
*/

var() Array<name>		BeltBones;		// List of the names of all the bullets
var() int				BeltLength;		// Number of bullets outside of belt(including hidden one in chamber)
var() name				BoxBone;		// Name of the ammo box bone
var   bool				bNoBox;			// Is the Ammo box not being used currently
var float MachinegunReloadAnimRate;
var() BUtil.FullSound	BoxOnSound;		// Sound to play when box clips on
var() BUtil.FullSound	BoxOffSound;	// Sound to play when box comes off
var() BUtil.FullSound	FlapUpSound;	// Sound to play when cover opens
var() BUtil.FullSound	FlapDownSound;	// Sound to play when cover closes
var() Sound				HandleOnSound;	//
var() Sound				HandleOffSound;	//

simulated function BringUp(optional Weapon PrevWeapon)
{
    local bool bWasResume;

    bWasResume = bReloadResumePending;

    if (bWasResume)
    {
        WeaponReloadResumeAnimation = GetMachinegunReloadResumeAnimation();
        WeaponReloadResumeAnimation2 = WeaponReloadResumeAnimation;
    }

    Super.BringUp(PrevWeapon);

    if (bWasResume)
    {
        if (WeaponReloadResumeAnimation == 'ReloadResumeFinishFew')
        {
            bNoBox = true;
            SetBoneScale(1, 0.0, BoxBone);
        }
        else
            SetBoxVisibility();

        SetBeltVisibility(AmmoAmount(0) + 1);
    }
    else
        SetBeltVisibility(MagAmmoRemaining);
}

simulated event AnimEnd(int Channel)
{
    local name AnimName;
    local float Frame;
    local float Rate;

    if (Channel == 0)
    {
        GetAnimParams(0, AnimName, Frame, Rate);

        //=============================================================
        // MACHINEGUN FIRE -> IDLE
        //=============================================================

        if (!bIsReloading && !bBallisticReload &&
            (AnimName == 'Fire' || AnimName == 'SightFire'))
        {
            SetBeltVisibility(MagAmmoRemaining);
            PlayIdle();
            return;
        }

        //=============================================================
        // MACHINEGUN RELOAD START -> RELOAD FINISH
        //=============================================================

        if (bBallisticReload &&
            (AnimName == 'ReloadStart' ||
             AnimName == 'ReloadStartFew' ||
             AnimName == 'ReloadStartNone' ||
             AnimName == 'ReloadStartShell' ||
             AnimName == 'ReloadStartBox'))
        {
            PlayReloadFinish();
            return;
        }

        //=============================================================
        // MACHINEGUN RELOAD FINISHED
        //=============================================================

        if (bIsReloading &&
            (AnimName == 'ReloadFinish' ||
             AnimName == 'ReloadFinishFew' ||
             AnimName == 'ReloadFinishCock' ||
             AnimName == 'ReloadFinishFewCock'))
        {
            if (Role < ROLE_Authority)
                ServerReloadAnimationFinished();

            bIsReloading = false;
            bBallisticReload = false;
            bBallisticReloadClipIn = false;
            bReloadEffectDone = false;
            bReloadResumePending = false;
            BallisticReloadStage = 0;

            PlayIdle();
            return;
        }
    }

    Super(BallisticWeapon).AnimEnd(Channel);
}

simulated function ClientReload()
{
    local float ReloadMulti;

    if (bHasAimingMode && bAimingRifle)
    {
        FireMode[1].bIsFiring = False;

        ZoomOut(false);
        if (Role < ROLE_Authority)
            ServerZoomOut(false);
    }

    if (KFPlayerReplicationInfo(Instigator.PlayerReplicationInfo) != None && KFPlayerReplicationInfo(Instigator.PlayerReplicationInfo).ClientVeteranSkill != None)
    {
        ReloadMulti = KFPlayerReplicationInfo(Instigator.PlayerReplicationInfo).ClientVeteranSkill.Static.GetReloadSpeedModifier(KFPlayerReplicationInfo(Instigator.PlayerReplicationInfo), self);
    }
    else
    {
        ReloadMulti = 1.0;
    }

    bIsReloading = true;
    MachinegunReloadAnimRate = ReloadAnimRate * ReloadMulti;

    PlayReload();
}

// Play different reload starting anims depending on the situation
simulated function PlayReload()
{
    local float AnimRate;

    AnimRate = MachinegunReloadAnimRate;

    if (AnimRate <= 0.0)
        AnimRate = ReloadAnimRate;

    if (bNoBox)
    {
        if (MagAmmoRemaining < 2)        // No Box, No Belt
            PlayAnim('ReloadStartNone', AnimRate, , 0.25);
        else                             // No Box, Belt present
            PlayAnim('ReloadStartShell', AnimRate, , 0.25);
    }
    else
    {
        if (MagAmmoRemaining < 2)        // Box Present, No Belt
            PlayAnim('ReloadStartBox', AnimRate, , 0.25);
        else if (MagAmmoRemaining < 12)   // Box Present, Belt too short
            PlayAnim('ReloadStartFew', AnimRate, , 0.25);
        else                             // Box and Belt Present
            PlayAnim('ReloadStart', AnimRate, , 0.25);
    }
}

// Play second half of reload anim. It will be different depending on how many bullets are being loaded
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
        PlayAnim('ReloadFinishFew', AnimRate, , 0.0);
    }
    else
    {
        SetBoxVisibility();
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

    if (ResumeAnim == 'ReloadResumeFinishFew')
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
        return 'ReloadResumeFinishFew';

    return 'ReloadResumeFinish';
}

simulated function PlayReloadResumeAnimation()
{
    PlayMachinegunReloadResume();
}

simulated function PlayReloadResumeAnimation2()
{
    PlayMachinegunReloadResume();
}

// Remove tween when playing idle
simulated function PlayIdle()
{
    if (bAimingRifle && IdleAimAnim != '' && HasAnim(IdleAimAnim))
        LoopAnim(IdleAimAnim, 1.0, 0.0);
    else
        LoopAnim(IdleAnim, 1.0, 0.0);
}

//Hides the ammo box if needed
simulated function SetBoxVisibility()
{
    if (AmmoAmount(0) < BeltLength + 1)
        bNoBox = true;
    else
        bNoBox = false;

    if (bNoBox)
        SetBoneScale(1, 0.0, BoxBone);
    else
        SetBoneScale(1, 1.0, BoxBone);
}

// Hides bullets on the visible belt
simulated function SetBeltVisibility(int Amount)
{
    local int i;
    local int ScaleSlot;

    for (i = 0; i < BeltBones.Length; i++)
    {
        ScaleSlot = i;

        if (ScaleSlot >= 1)
            ScaleSlot++;

        if (i < Amount && i < BeltLength)
            SetBoneScale(ScaleSlot, 1.0, BeltBones[i]);
        else
            SetBoneScale(ScaleSlot, 0.0, BeltBones[i]);
    }
}

// Run when cover is opened
simulated function Notify_MGFlapOpen()
{
	if (Level.NetMode != NM_Client)
		PlayOwnedSound(FlapUpSound.Sound,FlapUpSound.Slot,FlapUpSound.Volume,FlapUpSound.bNoOverride,FlapUpSound.Radius,FlapUpSound.Pitch,FlapUpSound.bAtten);
	else
	    class'BUtil'.static.PlayFullSound(self, FlapUpSound);
}

simulated function Notify_MGFlapOpen2() //For ReloadResume when ClipOut isnt played
{
    bBallisticClipOut = true;

    if (!bDualWeapon)
        BallisticReloadStage = 1;

    class'BUtil'.static.PlayFullSound(self, FlapUpSound, true);
}

// Run when cover is closed
simulated function Notify_MGFlapClose()
{
	if (Level.NetMode != NM_Client)
		PlayOwnedSound(FlapDownSound.Sound,FlapDownSound.Slot,FlapDownSound.Volume,FlapDownSound.bNoOverride,FlapDownSound.Radius,FlapDownSound.Pitch,FlapDownSound.bAtten);
	else
		class'BUtil'.static.PlayFullSound(self, FlapDownSound);
}
// Run ammo Box is pulled off
simulated function Notify_MGBoxOff()
{
	if (Level.NetMode != NM_Client)
		PlayOwnedSound(BoxOffSound.Sound,BoxOffSound.Slot,BoxOffSound.Volume,BoxOffSound.bNoOverride,BoxOffSound.Radius,BoxOffSound.Pitch,BoxOffSound.bAtten);
	else
		class'BUtil'.static.PlayFullSound(self, BoxOffSound);
}
// Run when ammo box is clipped on
simulated function Notify_MGBoxOn()
{
	if (Level.NetMode != NM_Client)
		PlayOwnedSound(BoxOnSound.Sound,BoxOnSound.Slot,BoxOnSound.Volume,BoxOnSound.bNoOverride,BoxOnSound.Radius,BoxOnSound.Pitch,BoxOnSound.bAtten);
	else
		class'BUtil'.static.PlayFullSound(self, BoxOnSound);
}

simulated function bool HasAmmo()
{
    if (FireMode[0] == None)
        return false;

    if (AmmoAmount(0) >= FireMode[0].AmmoPerFire)
        return true;

    return false;
}

defaultproperties
{
    BeltBones(0)="Bullet1"
    BeltBones(1)="Bullet2"
    BeltBones(2)="Bullet3"
    BeltBones(3)="Bullet4"
    BeltBones(4)="Bullet5"
    BeltBones(5)="Bullet6"
    BeltBones(6)="Bullet7"
    BeltBones(7)="Bullet8"
    BeltBones(8)="Bullet9"
    BeltBones(9)="Bullet10"
    BeltLength=11
    BoxBone="AmmoBox"
    BoxOnSound=(Volume=1.000000,Radius=24.000000,Slot=SLOT_Interact,Pitch=1.000000,bAtten=True)
    BoxOffSound=(Volume=1.000000,Radius=24.000000,Slot=SLOT_Interact,Pitch=1.000000,bAtten=True)
    FlapUpSound=(Volume=1.000000,Radius=24.000000,Slot=SLOT_Interact,Pitch=1.000000,bAtten=True)
    FlapDownSound=(Volume=1.000000,Radius=24.000000,Slot=SLOT_Interact,Pitch=1.000000,bAtten=True)
	
	WeaponReloadResumeAnimation="ReloadResumeFinish"
	WeaponReloadResumeAnimation2="ReloadResumeFinishFew"
}