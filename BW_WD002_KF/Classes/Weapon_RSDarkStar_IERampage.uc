class Weapon_RSDarkStar_IERampage extends DGVEmitter
    placeable;

defaultproperties
{
     DisableDGV(0)=1
     DisableDGV(1)=1
     DisableDGV(2)=1
     DisableDGV(4)=1
     DisableDGV(5)=1
     EmitterZTestSwitches(5)=ZM_OffWhenVisible

     Begin Object Class=SpriteEmitter Name=SpriteEmitter0
         UseDirectionAs=PTDU_Normal
         ProjectionNormal=(X=1.000000,Z=0.000000)
         UseColorScale=True
         FadeOut=True
         FadeIn=True
         RespawnDeadParticles=False
         UseSizeScale=True
         UseRegularSizeScale=False
         UniformSize=True
         AutomaticInitialSpawning=False
         ColorScale(0)=(Color=(G=224,R=255,A=255))
         ColorScale(1)=(RelativeTime=0.121429,Color=(G=128,R=255,A=255))
         ColorScale(2)=(RelativeTime=0.703571,Color=(R=255,A=255))
         ColorScale(3)=(RelativeTime=1.000000,Color=(R=255,A=255))
         Opacity=0.830000
         FadeOutStartTime=0.148000
         FadeInEndTime=0.048000
         CoordinateSystem=PTCS_Relative
         MaxParticles=1
         SizeScale(0)=(RelativeSize=0.100000)
         SizeScale(1)=(RelativeTime=0.610000,RelativeSize=0.700000)
         SizeScale(2)=(RelativeTime=1.000000,RelativeSize=1.000000)
         StartSizeRange=(X=(Min=400.000000,Max=400.000000),Y=(Min=400.000000,Max=400.000000),Z=(Min=400.000000,Max=400.000000))
         InitialParticlesPerSecond=5000.000000
         Texture=Texture'BWKF_WD002_RSDS_T.DarkStar.DarkShock'
         SecondsBeforeInactive=0.000000
         LifetimeRange=(Min=0.500000,Max=0.500000)
     End Object
     Emitters(0)=SpriteEmitter'Weapon_RSDarkStar_IERampage.SpriteEmitter0'

     Begin Object Class=SpriteEmitter Name=SpriteEmitter3
         UseDirectionAs=PTDU_Up
         FadeOut=True
         FadeIn=True
         RespawnDeadParticles=False
         AutomaticInitialSpawning=False
         UseRandomSubdivision=True
         ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
         ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
         ColorMultiplierRange=(Y=(Min=0.250000,Max=0.250000),Z=(Min=0.000000,Max=0.000000))
         Opacity=0.520000
         FadeOutStartTime=0.150000
         FadeInEndTime=0.045000
         MaxParticles=80
         //AddLocationFromOtherEmitter=3
         StartSizeRange=(X=(Min=8.000000,Max=8.000000),Y=(Min=40.000000,Max=40.000000),Z=(Min=40.000000,Max=40.000000))
         InitialParticlesPerSecond=100.000000
         Texture=Texture'BWKF_Core_T.Particles.FlameParts'
         TextureUSubdivisions=4
         TextureVSubdivisions=4
         SecondsBeforeInactive=0.000000
         LifetimeRange=(Min=0.500000,Max=0.500000)
         //AddVelocityFromOtherEmitter=3
         //AddVelocityMultiplierRange=(X=(Min=0.200000,Max=0.200000),Y=(Min=0.200000,Max=0.200000),Z=(Min=0.200000,Max=0.200000))
     End Object
     Emitters(4)=SpriteEmitter'Weapon_RSDarkStar_IERampage.SpriteEmitter3'

     Begin Object Class=SpriteEmitter Name=SpriteEmitter5
         UseColorScale=True
         FadeOut=True
         FadeIn=True
         RespawnDeadParticles=False
         SpinParticles=True
         UseSizeScale=True
         UseRegularSizeScale=False
         UniformSize=True
         AutomaticInitialSpawning=False
         UseRandomSubdivision=True
         ColorScale(0)=(Color=(R=255,A=255))
         ColorScale(1)=(RelativeTime=0.114286,Color=(B=192,G=224,R=255,A=255))
         ColorScale(2)=(RelativeTime=0.200000,Color=(G=128,R=255,A=255))
         ColorScale(3)=(RelativeTime=0.289286,Color=(G=128,R=255,A=255))
         ColorScale(4)=(RelativeTime=0.428571,Color=(G=32,R=255,A=255))
         ColorScale(5)=(RelativeTime=1.000000,Color=(R=255,A=255))
         Opacity=0.530000
         FadeOutStartTime=0.270000
         FadeInEndTime=0.050000
         MaxParticles=30
         StartLocationOffset=(X=12.000000,Z=8.000000)
         StartLocationRange=(X=(Min=-4.000000,Max=4.000000),Y=(Min=-4.000000,Max=4.000000))
         StartSpinRange=(X=(Min=0.480000,Max=0.520000))
         SizeScale(0)=(RelativeSize=0.300000)
         SizeScale(1)=(RelativeTime=0.170000,RelativeSize=1.000000)
         SizeScale(2)=(RelativeTime=0.370000,RelativeSize=0.750000)
         SizeScale(3)=(RelativeTime=1.000000,RelativeSize=0.500000)
         StartSizeRange=(X=(Min=20.000000,Max=20.000000),Y=(Min=20.000000,Max=20.000000),Z=(Min=20.000000,Max=20.000000))
         InitialParticlesPerSecond=15.000000
         Texture=Texture'BWKF_Core_T.Particles.BlazingSubdivide'
         TextureUSubdivisions=4
         TextureVSubdivisions=2
         SecondsBeforeInactive=0.000000
         LifetimeRange=(Min=1.000000,Max=1.000000)
         StartVelocityRange=(X=(Max=6.000000),Y=(Min=-6.000000,Max=6.000000),Z=(Min=90.000000,Max=90.000000))
     End Object
     Emitters(6)=SpriteEmitter'Weapon_RSDarkStar_IERampage.SpriteEmitter5'

     Begin Object Class=SpriteEmitter Name=SpriteEmitter9
         FadeOut=True
         FadeIn=True
         RespawnDeadParticles=False
         SpinParticles=True
         UseSizeScale=True
         UseRegularSizeScale=False
         UniformSize=True
         AutomaticInitialSpawning=False
         ColorScale(0)=(Color=(B=255,G=255,R=255,A=255))
         ColorScale(1)=(RelativeTime=1.000000,Color=(B=255,G=255,R=255,A=255))
         ColorMultiplierRange=(X=(Min=0.100000,Max=0.100000),Y=(Min=0.000000,Max=0.000000),Z=(Min=0.150000,Max=0.150000))
         Opacity=0.720000
         FadeOutStartTime=0.740000
         FadeInEndTime=0.220000
         MaxParticles=20
         StartLocationOffset=(X=16.000000,Z=32.000000)
         SpinsPerSecondRange=(X=(Max=0.050000))
         StartSpinRange=(X=(Max=1.000000))
         SizeScale(0)=(RelativeSize=0.200000)
         SizeScale(1)=(RelativeTime=0.340000,RelativeSize=0.150000)
         SizeScale(2)=(RelativeTime=0.740000,RelativeSize=0.500000)
         SizeScale(3)=(RelativeTime=1.000000,RelativeSize=1.000000)
         StartSizeRange=(X=(Min=70.000000,Max=70.000000),Y=(Min=70.000000,Max=70.000000),Z=(Min=70.000000,Max=70.000000))
         InitialParticlesPerSecond=7.000000
         DrawStyle=PTDS_AlphaBlend
         Texture=Texture'BWKF_Core_T.Effects.Smoke7'
         SecondsBeforeInactive=0.000000
         LifetimeRange=(Min=1.000000,Max=1.000000)
         StartVelocityRange=(X=(Max=10.000000),Y=(Min=-10.000000,Max=10.000000),Z=(Min=80.000000,Max=80.000000))
         VelocityLossRange=(Z=(Min=0.800000,Max=0.800000))
     End Object
     Emitters(7)=SpriteEmitter'Weapon_RSDarkStar_IERampage.SpriteEmitter9'

     AutoDestroy=True
     LightType=LT_Pulse
     LightEffect=LE_NonIncidence
     LightBrightness=160.000000
     LightRadius=32.000000
     LightPeriod=3
}