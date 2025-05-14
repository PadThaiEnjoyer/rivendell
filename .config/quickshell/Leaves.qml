import Quickshell
import QtQuick
import QtQuick.Particles

ParticleSystem {
	x: 0; y: 0
	width: 500

	ImageParticle {
		groups: ["leaf1"]
		sprites: Sprite {
			source: "leaf1.png"
			//frameCount: 6
			//frameDuration: 80
		}
		color: "#3a4f44"
		spritesInterpolate: false

		rotationVariation: 360
		//rotationVelocityVariation: 360
	}

	ImageParticle {
		groups: ["leaf2"]
		sprites: Sprite {
			source: "leaf2.png"
		}
		color: "#41564e"
		rotationVariation: 360
	}

	Emitter {
		anchors.bottom: parent.top
		anchors.left: parent.left
		anchors.right: parent.right

		group: "leaf1"
		emitRate: 0.5
		lifeSpan: 5000
		lifeSpanVariation: 1000

		size: 10
		//endSize: 40
		sizeVariation: 5

		//velocity: AngleDirection {
		//	angleVariation: 360
		//	magnitude: 80
		//	magnitudeVariation: 100
		//}
	}

	Emitter {
		anchors.bottom: parent.top
		anchors.left: parent.left
		anchors.right: parent.right

		group: "leaf2"
		emitRate: 0.5
		lifeSpan: 5000
		lifeSpanVariation: 1000

		size: 10
		//endSize: 40
		sizeVariation: 5

		//velocity: AngleDirection {
		//	angleVariation: 360
		//	magnitude: 80
		//	magnitudeVariation: 100
		//}
	}

	Gravity {
		groups: ["leaf1", "leaf2"]
		magnitude: 50
	}

	Turbulence {
		groups: ["leaf1", "leaf2"]
		strength: 64
	}
}
