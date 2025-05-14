import Quickshell
import QtQuick
import QtQuick.Particles

ParticleSystem {
	x: 170; y: 370
	width: 200

	ImageParticle {
		groups: ["water"]
		//sprites: Sprite {
		//	source: "leaf1.png"
		//	//frameCount: 6
		//	//frameDuration: 80
		//}
		spritesInterpolate: false

		rotationVariation: 360
		rotationVelocityVariation: 360
	}

	ImageParticle {
		groups: ["trail"]
		source: "qrc:///particleresources/glowdot.png"
		color: "#00333333"
		z: -2
	}

	Emitter {
		anchors.bottom: parent.top
		anchors.left: parent.left
		anchors.right: parent.right

		group: "water"
		emitRate: 10
		lifeSpan: 5000
		lifeSpanVariation: 1000

		size: 50
		endSize: 40
		sizeVariation: 30

		velocity: AngleDirection {
			angleVariation: 40
			magnitude: 30
			magnitudeVariation: 50
		}
	}

	TrailEmitter {
		follow: "water"
		group: "trail"
		emitRatePerParticle: 20

		size: 36
		sizeVariation: 8
		endSize: 16

		//velocity: AngleDirection {
		//	angleVariation: 360
		//	magnitude: 20
		//	magnitudeVariation: 10
		//}
	}

	Gravity {
		groups: ["water"]
		magnitude: 50
	}

	Turbulence {
		groups: ["trail"]
		strength: 16
	}
}
