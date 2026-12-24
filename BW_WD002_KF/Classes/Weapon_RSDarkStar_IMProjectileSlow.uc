//=============================================================================
// Weapon_RSDarkStar_IMProjectileSlow.
//
// by Nolan "Dark Carnivour" Richert.
// Copyright(c) 2006 RuneStorm. All Rights Reserved.
//=============================================================================
class Weapon_RSDarkStar_IMProjectileSlow extends BCImpactManager;

simulated function Initialize (int HitSurfaceType, vector Norm, optional byte Flags)
{
	if (HitSurfaceType > 2)
	{
		HitSoundVolume = 0.700000;
		HitSoundRadius = 96.000000;
	}
	super.Initialize(HitSurfaceType, Norm, Flags);
}

defaultproperties
{
     HitEffects(0)=Class'BW_WD002_KF.Weapon_RSDarkStar_IEGeneral'
     HitEffects(1)=Class'BW_WD002_KF.Weapon_RSDarkStar_IEPlayerHit'
     HitEffects(2)=Class'BW_WD002_KF.Weapon_RSDarkStar_IEPlayerKill'
     HitEffects(3)=Class'BW_WD002_KF.Weapon_RSDarkStar_IEFastGeneral'
     HitEffects(4)=Class'BW_WD002_KF.Weapon_RSDarkStar_IEFastPlayerHit'
     HitEffects(5)=Class'BW_WD002_KF.Weapon_RSDarkStar_IEProjectileCombo'
     HitDecals(0)=Class'BW_WD002_KF.Weapon_RSDarkStar_ADProjectileSlow'
     HitDecals(1)=Class'BW_WD002_KF.Weapon_RSDarkStar_ADProjectileSlow'
     HitDecals(2)=Class'BW_WD002_KF.Weapon_RSDarkStar_ADProjectileSlow'
     HitDecals(3)=Class'BW_WD002_KF.Weapon_RSDarkStar_ADProjectileFast'
     HitDecals(4)=Class'BW_WD002_KF.Weapon_RSDarkStar_ADProjectileFast'
     HitSounds(0)=Sound'BWKF_WD002_RSDS_SN.RSDS.Dark-SlowImpact'
     HitSounds(1)=Sound'BWKF_WD002_RSDS_SN.RSDS.Dark-SlowImpact'
     HitSounds(2)=Sound'BWKF_WD002_RSDS_SN.RSDS.Dark-SlowImpact'
     HitSounds(3)=Sound'BWKF_WD002_RSDS_SN.RSDS.Dark-Impact'
     HitSounds(4)=Sound'BWKF_WD002_RSDS_SN.RSDS.Dark-Impact'
     HitSoundVolume=1.300000
     HitSoundRadius=256.000000
}