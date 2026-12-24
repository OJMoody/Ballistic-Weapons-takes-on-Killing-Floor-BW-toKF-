class Weapon_GRS9Pistol_Main extends BallisticWeapon;

//=============================================================================
// GRS9 AMBIENT FX
//=============================================================================

var Weapon_GRS9Pistol_AmbientFX AmbientFX;
var Weapon_GRS9Pistol_LaserGlowFX LaserGlowFX;


//=============================================================================
// HANDLE PICKUP QUERY
//=============================================================================

function bool HandlePickupQuery(Pickup Item)
{
	if (Item.InventoryType == Class)
	{
		if (KFPlayerController(Instigator.Controller) != None)
		{
			KFPlayerController(Instigator.Controller).PendingAmmo = WeaponPickup(Item).AmmoAmount[0];
		}

		return false;
	}

	return Super.HandlePickupQuery(Item);
}


//=============================================================================
// GRS9 SECONDARY FIRE
//=============================================================================

simulated function Weapon_GRS9Pistol_SecondaryFire GetGRS9SecondaryFire()
{
	if (FireMode[1] == None)
		return None;

	return Weapon_GRS9Pistol_SecondaryFire(FireMode[1]);
}


//=============================================================================
// GRS9 HUD
//=============================================================================

simulated function UpdateGRS9HUD()
{
	local Weapon_GRS9Pistol_SecondaryFire GRS9Fire;

	GRS9Fire = GetGRS9SecondaryFire();

	if (GRS9Fire == None)
	{
		HUDWeaponBatteryValue = 0;
		HUDWeaponHeatValue = 0;
		return;
	}

	if (GRS9Fire.GRS9BatteryCapacity > 0.0)
		HUDWeaponBatteryValue = int(FClamp((GRS9Fire.GRS9Battery / GRS9Fire.GRS9BatteryCapacity) * 100.0, 0.0, 100.0));
	else
		HUDWeaponBatteryValue = 0;

	HUDWeaponHeatValue = int(FClamp(GRS9Fire.GRS9Heat * 100.0, 0.0, 100.0));
}

simulated function UpdateGRS9AmbientFX()
{
	local Weapon_GRS9Pistol_SecondaryFire GRS9Fire;

	if (AmbientFX == None)
		return;

	GRS9Fire = GetGRS9SecondaryFire();

	if (GRS9Fire == None)
		return;

	AmbientFX.SetReadyIndicator(!GRS9Fire.IsFiring() && !GRS9Fire.bGRS9HeatCooling && GRS9Fire.GRS9Battery > 0.0);

	if (GRS9Fire.IsFiring())
	{
		AmbientFX.SetRedIndicator(2);
		AmbientFX.SetFireGlow(True);
	}
	else if (GRS9Fire.GRS9Battery < GRS9Fire.GRS9BatteryCapacity)
	{
		AmbientFX.SetRedIndicator(1);
		AmbientFX.SetFireGlow(False);
	}
	else
	{
		AmbientFX.SetRedIndicator(0);
		AmbientFX.SetFireGlow(False);
	}
}


//=============================================================================
// AMBIENT FX TUNING
//=============================================================================

simulated function RefreshGRS9AmbientFX()
{
	if (AmbientFX != None)
	{
		AmbientFX.Destroy();
		AmbientFX = None;
	}

	if (Instigator == None || !Instigator.IsLocallyControlled())
		return;

	AmbientFX = Spawn(class'Weapon_GRS9Pistol_AmbientFX');

	if (AmbientFX != None)
	{
		AmbientFX.bHidden = True;

		class'BallisticEmitter'.static.ScaleEmitter(AmbientFX, DrawScale * 0.15);

		if (Hand < 0)
			AmbientFX.InvertY();

		UpdateGRS9AmbientFX();
	}
}


//=============================================================================
// MAGAZINE STATE
//=============================================================================

simulated function bool IsMagazineEmpty()
{
	return MagAmmoRemaining <= 0;
}

simulated function UpdateGRS9AnimationSet()
{
	if (IsMagazineEmpty())
	{
		IdleAnim = 'IdleOpen';
		IdleAimAnim = 'SightIdleOpen';
		ReloadAnim = 'ReloadOpen';
		SelectAnim = 'PulloutOpen';
		PutDownAnim = 'PutawayOpen';
		WeaponReloadResumeAnimation = 'ReloadResumeOpen';
	}
	else
	{
		IdleAnim = 'Idle';
		IdleAimAnim = 'SightIdle';
		ReloadAnim = 'Reload';
		SelectAnim = 'Pullout';
		PutDownAnim = 'Putaway';
		WeaponReloadResumeAnimation = 'ReloadResume';
	}
}


//=============================================================================
// WEAPON TICK
//=============================================================================

simulated function WeaponTick(float dt)
{
	local Weapon_GRS9Pistol_SecondaryFire GRS9Fire;

	Super.WeaponTick(dt);

	GRS9Fire = GetGRS9SecondaryFire();

	if (GRS9Fire != None)
		GRS9Fire.UpdateGRS9Laser(dt);

	if (GRS9Fire == None || !GRS9Fire.bGRS9LaserCharging || bBWThirdPersonCamera)
		DestroyGRS9LaserGlowFX();

	UpdateGRS9HUD();
	UpdateGRS9AmbientFX();
}


//=============================================================================
// ANIMATION END
//=============================================================================

simulated function AnimEnd(int Channel)
{
	local Weapon_GRS9Pistol_SecondaryFire GRS9Fire;

	GRS9Fire = GetGRS9SecondaryFire();

	if (GRS9Fire != None && GRS9Fire.GRS9AnimEnd(Channel))
		return;

	Super.AnimEnd(Channel);
}


//=============================================================================
// IDLE
//=============================================================================

simulated function PlayIdle()
{
	UpdateGRS9AnimationSet();

	Super.PlayIdle();
}


//=============================================================================
// RELOAD
//=============================================================================

simulated function ClientReload()
{
	Super.ClientReload();
}


//=============================================================================
// RELOAD
//=============================================================================

exec function ReloadMeNow()
{
    if (bIsReloading || bBallisticReload || bBallisticReloadClipIn)
		return;
	
	UpdateGRS9AnimationSet();

    Super.ReloadMeNow();
}


//=============================================================================
// BRING UP
//=============================================================================

simulated function BringUp(optional Weapon PrevWeapon)
{
	local Weapon_GRS9Pistol_SecondaryFire GRS9Fire;

	UpdateGRS9AnimationSet();

	Super.BringUp(PrevWeapon);

	GRS9Fire = GetGRS9SecondaryFire();

	if (GRS9Fire != None)
		GRS9Fire.GRS9RechargeDelay = GRS9Fire.GRS9RechargeDelayTime;

	bShowHUDWeaponBattery = True;
	bShowHUDWeaponHeat = True;

	RefreshGRS9AmbientFX();

	UpdateGRS9AmbientFX();
	UpdateGRS9HUD();
	UpdateGRS9AnimationSet();
}


//=============================================================================
// PUT DOWN
//=============================================================================

simulated function bool PutDown()
{
	local Weapon_GRS9Pistol_SecondaryFire GRS9Fire;
	local bool bPutDown;

	GRS9Fire = GetGRS9SecondaryFire();

	if (GRS9Fire != None)
		GRS9Fire.ResetGRS9Laser();

	UpdateGRS9AnimationSet();

	bPutDown = Super.PutDown();

	if (bPutDown)
	{
		bShowHUDWeaponBattery = False;
		bShowHUDWeaponHeat = False;

		if (AmbientFX != None)
		{
			AmbientFX.Destroy();
			AmbientFX = None;
		}

		DestroyGRS9LaserGlowFX();
	}

	return bPutDown;
}

//=============================================================================
// FIRST PERSON RENDERING
//=============================================================================

simulated event RenderOverlays(Canvas C)
{
	local Weapon_GRS9Pistol_SecondaryFire GRS9Fire;
	local Coords AmbientCoords;
	local Rotator AmbientRot;

	Super.RenderOverlays(C);

	GRS9Fire = GetGRS9SecondaryFire();

	if (GRS9Fire != None)
		GRS9Fire.DrawGRS9Laser(C);

	if (!bBWThirdPersonCamera && ClientState != WS_Hidden && !IsInState('Lowered'))
	{
		AmbientCoords = GetBoneCoords('tip2');

		if (Hand < 0)
			AmbientRot = OrthoRotation(AmbientCoords.XAxis, -AmbientCoords.YAxis, AmbientCoords.ZAxis);
		else
			AmbientRot = OrthoRotation(AmbientCoords.XAxis, AmbientCoords.YAxis, AmbientCoords.ZAxis);

		//=========================================================
		// AMBIENT FX
		//=========================================================

		if (AmbientFX != None)
		{
			AmbientFX.SetLocation(AmbientCoords.Origin);
			AmbientFX.SetRotation(AmbientRot);

			C.DrawActor(AmbientFX, False, False, DisplayFOV);
		}

		//=========================================================
		// LASER CHARGE GLOW FX
		//=========================================================

		if (GRS9Fire != None && GRS9Fire.bGRS9LaserCharging)
		{
			if (LaserGlowFX == None)
			{
				LaserGlowFX = Spawn(class'Weapon_GRS9Pistol_LaserGlowFX');

				if (LaserGlowFX != None)
				{
					LaserGlowFX.bHidden = True;

					if (CurrentWeaponMode == 2)
						class'BallisticEmitter'.static.ScaleEmitter(LaserGlowFX, DrawScale * 0.5);
					else
						class'BallisticEmitter'.static.ScaleEmitter(LaserGlowFX, DrawScale * 0.3);

					if (Hand < 0)
						LaserGlowFX.InvertY();
				}
			}

			if (LaserGlowFX != None)
			{
				LaserGlowFX.SetLocation(AmbientCoords.Origin);
				LaserGlowFX.SetRotation(AmbientRot);

				C.DrawActor(LaserGlowFX, False, False, DisplayFOV);
			}
		}
	}
}


//=============================================================================
// CONVERT WORLD FOV TO WEAPON DISPLAY FOV
//=============================================================================

simulated function vector ConvertFOVs(vector InVec, float InFOV, float OutFOV, float Distance)
{
	local vector ViewLoc, OutVec, Dir, X, Y, Z;
	local rotator ViewRot;

	ViewLoc = Instigator.Location + Instigator.EyePosition();
	ViewRot = Instigator.GetViewRotation();

	Dir = InVec - ViewLoc;

	GetAxes(ViewRot, X, Y, Z);

	OutVec.X = Distance / tan(OutFOV * PI / 360);
	OutVec.Y = (Dir dot Y) * (Distance / tan(InFOV * PI / 360)) / (Dir dot X);
	OutVec.Z = (Dir dot Z) * (Distance / tan(InFOV * PI / 360)) / (Dir dot X);

	OutVec = OutVec >> ViewRot;

	return OutVec + ViewLoc;
}


//=============================================================================
// GRS9 LASER GLOW FX
//=============================================================================

simulated function DestroyGRS9LaserGlowFX()
{
	if (LaserGlowFX != None)
	{
		LaserGlowFX.Destroy();
		LaserGlowFX = None;
	}
}

simulated function Destroyed()
{
	if (AmbientFX != None)
	{
		AmbientFX.Destroy();
		AmbientFX = None;
	}

	DestroyGRS9LaserGlowFX();

	Super.Destroyed();
}


//=============================================================================
// DEFAULT PROPERTIES
//=============================================================================

defaultproperties
{
	FireModeClass(0)=Class'BW_WD004_KF.Weapon_GRS9Pistol_PrimaryFire'
	FireModeClass(1)=Class'BW_WD004_KF.Weapon_GRS9Pistol_SecondaryFire'
	MeleeFireClass=Class'BW_WD004_KF.Weapon_GRS9Pistol_MeleeFire'
	PickupClass=Class'BW_WD004_KF.Weapon_GRS9Pistol_Pickup'
	AttachmentClass=Class'BW_WD004_KF.Weapon_GRS9Pistol_Attachment'
	
	HUDWeaponBatteryIcon=Texture'BWKF_WD004_GRS9_T.Icons.Hud_Battery'
	HUDWeaponHeatIcon=Texture'BWKF_WD004_GRS9_T.Icons.Hud_Heat'

	SelectSoundRef="BWKF_WD004_GRS9_SN.GRS9.Glk-Pullout"
	PulloutSound=(Sound=Sound'BWKF_WD004_GRS9_SN.GRS9.Glk-Pullout',Volume=1.000000,Radius=24.000000,Slot=SLOT_Interact,Pitch=1.000000,bAtten=True)
	PutAwaySound=(Sound=Sound'BWKF_WD004_GRS9_SN.GRS9.Glk-Putaway',Volume=1.000000,Radius=24.000000,Slot=SLOT_Interact,Pitch=1.000000,bAtten=True)
	SlideInSound=(Sound=Sound'BWKF_WD004_GRS9_SN.GRS9.Glk-Slide')
	ClipOutSound=(Sound=Sound'BWKF_WD004_GRS9_SN.GRS9.Glk-ClipOut')
	ClipHitSound=(Sound=Sound'BWKF_WD004_GRS9_SN.GRS9.Glk-ClipIn')
	ClipInSound=(Sound=Sound'BWKF_WD004_GRS9_SN.GRS9.Glk-ClipHit')

	WeaponReloadAnim=Reload_Single9mm
	ItemName="GRS-9 Pistol"
	Description="The GRS9 from Drake & Co. is used primarily by inner core planets for law enforcement purposes. The additional laser unit adds an alternative attack to the GRS9. The laser unit can be held down, for varying amount of time depending on the charge, releasing a searing beam upon enemies. This drains the rechargeable battery however, which must be left to replenish when empty."

	MagCapacity=18

	Mesh=Mesh'BWKF_WD004_GRS9_A.GRS9_FP_Mesh'

	WeaponModes(0)=(ModeName="Auto",ModeID="WM_FullAuto",bUnavailable=True)
	WeaponModes(1)=(ModeName="Laser: Quick Charge",ModeID="WM_FullAuto")
	WeaponModes(2)=(ModeName="Laser: Overcharge",ModeID="WM_FullAuto")
	CurrentWeaponMode=1

	Priority=4
	InventoryGroup=2
	GroupOffset=13
	Weight=4.000000
	bModeZeroCanDryFire=True
	SellValue=300
	bPlusOne=True

	PlayerIronSightFOV=65
	ZoomTime=0.25
	FastZoomOutTime=0.15
	bHasAimingMode=True

	HudImage=Texture'BWKF_WD004_GRS9_T.Icons.MedIcon_Glock_Unselected'
	SelectedHudImage=Texture'BWKF_WD004_GRS9_T.Icons.MedIcon_Glock_Selected'
	TraderInfoTexture=Texture'BWKF_WD004_GRS9_T.Icons.MedIcon_Glock'

	WeaponInertiaADSScale=0.01
	BobDamping=0.4

	SightOffset=(X=15.000000)
	PlayerViewOffset=(X=4.000000,Y=6.000000,Z=-6.000000)
	SightFXClass=Class'BW_WD004_KF.Weapon_GRS9Pistol_SightLEDs'
	SightFXBone="Slide"
}