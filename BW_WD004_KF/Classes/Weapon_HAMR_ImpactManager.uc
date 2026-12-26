//=============================================================================
// Weapon_HAMR_ImpactManager.
//
// ImpactManager subclass for HAMR Shells
//
// by Nolan "Dark Carnivour" Richert.
// Copyright(c) 2007 RuneStorm. All Rights Reserved.
//=============================================================================
class Weapon_HAMR_ImpactManager extends BCImpactManager;

var() float		SurfaceRange;
var() float		MinFluidDepth;

simulated function SpawnEffects (int HitSurfaceType, vector Norm, optional byte Flags)
{
	local vector WLoc, WNorm;
	local bool bHitWater;
	local float ImpactDepth;

	if (Level.NetMode == NM_DedicatedServer)
		return;

	if (PhysicsVolume.bWaterVolume)
	{
		bHitWater = !PhysicsVolume.TraceThisActor(WLoc, WNorm, Location, Location + vect(0,0,1)*SurfaceRange);
		ImpactDepth = WLoc.Z - Location.Z;
		if (ImpactDepth > MinFluidDepth)
		{
			if (bHitWater && ImpactDepth < SurfaceRange)
				Spawn (Class'IE_WaterSurfaceBlast', Owner,, WLoc);
			HitEffects[HitSurfaceType]=Class'IE_UnderWaterExplosion';
			HitSounds[HitSurfaceType]=SoundGroup'BWKF_Core_SN.Explosions.Explode-UW';
		}
	}
	super.SpawnEffects(HitSurfaceType, Norm, Flags);
}
/*
	EST_Default,	0
	EST_Rock,		1
	EST_Dirt,		2
	EST_Metal,		3
	EST_Wood,		4
	EST_Plant,		5
	EST_Flesh,		6
    EST_Ice,		7
    EST_Snow,		8
    EST_Water,		9
    EST_Glass,		10
*/

defaultproperties
{
     SurfaceRange=384.000000
     MinFluidDepth=128.000000
     HitEffects(0)=Class'BW_WD004_KF.Weapon_HAMR_ExplosionIE'
     HitEffects(1)=Class'BW_WD004_KF.Weapon_HAMR_ExplosionDirtIE'
     HitEffects(2)=Class'BW_WD004_KF.Weapon_HAMR_ExplosionDirtIE'
     HitEffects(3)=Class'BW_WD004_KF.Weapon_HAMR_ExplosionIE'
     HitEffects(4)=Class'BW_WD004_KF.Weapon_HAMR_ExplosionDirtIE'
     HitEffects(5)=Class'BW_WD004_KF.Weapon_HAMR_ExplosionDirtIE'
     HitEffects(6)=Class'BW_WD004_KF.Weapon_HAMR_ExplosionIE'
     HitEffects(7)=Class'BW_WD004_KF.Weapon_HAMR_ExplosionIE'
     HitEffects(8)=Class'BW_WD004_KF.Weapon_HAMR_ExplosionIE'
     HitEffects(9)=Class'BW_WD004_KF.Weapon_HAMR_ExplosionDirtIE'
     HitEffects(10)=Class'BW_WD004_KF.Weapon_HAMR_ExplosionIE'
     HitDecals(0)=Class'BW_Core_KF.AD_Explosion'
     HitSounds(0)=SoundGroup'BWKF_WD004_HAMR_SN.HAMR.Art-Explode'
     HitSoundVolume=1.500000
     HitSoundRadius=1024.000000
     EffectBackOff=96.000000
}