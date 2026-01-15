/* ============================================
   3D KEYCAP STACK
   Three.js Interactive Keycap Display
   ============================================ */

class KeycapStack {
    constructor() {
        this.container = document.getElementById('keycap-stack');
        this.canvas = document.getElementById('keycap-canvas');

        if (!this.container || !this.canvas) return;

        this.scene = null;
        this.camera = null;
        this.renderer = null;
        this.keycaps = [];
        this.mouse = { x: 0, y: 0 };
        this.targetRotation = { x: 0, y: 0 };
        this.currentRotation = { x: 0, y: 0 };
        this.clock = new THREE.Clock();
        this.isInitialized = false;
        this.scrollProgress = 0;

        this.colors = [
            { main: 0x667eea, accent: 0x764ba2 },
            { main: 0xf093fb, accent: 0xf5576c },
            { main: 0x4facfe, accent: 0x00f2fe },
            { main: 0xfa709a, accent: 0xfee140 },
            { main: 0xa8edea, accent: 0xfed6e3 }
        ];

        this.init();
    }

    init() {
        // Scene
        this.scene = new THREE.Scene();

        // Camera
        const aspect = this.container.clientWidth / this.container.clientHeight;
        this.camera = new THREE.PerspectiveCamera(45, aspect, 0.1, 1000);
        this.camera.position.z = 8;

        // Renderer
        this.renderer = new THREE.WebGLRenderer({
            canvas: this.canvas,
            antialias: true,
            alpha: true,
            powerPreference: 'high-performance'
        });
        this.renderer.setSize(this.container.clientWidth, this.container.clientHeight);
        this.renderer.setPixelRatio(Math.min(window.devicePixelRatio, 2));
        this.renderer.setClearColor(0x000000, 0);
        this.renderer.shadowMap.enabled = true;
        this.renderer.shadowMap.type = THREE.PCFSoftShadowMap;

        // Lights
        this.setupLights();

        // Create keycaps
        this.createKeycaps();

        // Events
        window.addEventListener('resize', () => this.onResize());
        this.container.addEventListener('mousemove', (e) => this.onMouseMove(e));
        this.container.addEventListener('mouseleave', () => this.onMouseLeave());

        // Setup scroll interaction
        this.setupScrollInteraction();

        this.isInitialized = true;
        this.animate();
    }

    setupLights() {
        // Ambient light
        const ambientLight = new THREE.AmbientLight(0xffffff, 0.4);
        this.scene.add(ambientLight);

        // Main directional light
        const mainLight = new THREE.DirectionalLight(0xffffff, 1);
        mainLight.position.set(5, 5, 5);
        mainLight.castShadow = true;
        mainLight.shadow.mapSize.width = 2048;
        mainLight.shadow.mapSize.height = 2048;
        mainLight.shadow.camera.near = 0.5;
        mainLight.shadow.camera.far = 50;
        this.scene.add(mainLight);

        // Accent lights for color
        const purpleLight = new THREE.PointLight(0x667eea, 0.8, 20);
        purpleLight.position.set(-3, 2, 3);
        this.scene.add(purpleLight);

        const pinkLight = new THREE.PointLight(0xf093fb, 0.6, 20);
        pinkLight.position.set(3, -2, 3);
        this.scene.add(pinkLight);

        const cyanLight = new THREE.PointLight(0x4facfe, 0.4, 15);
        cyanLight.position.set(0, 3, 2);
        this.scene.add(cyanLight);
    }

    createKeycapGeometry() {
        // Create a more detailed keycap shape
        const shape = new THREE.Shape();
        const width = 0.9;
        const height = 0.9;
        const radius = 0.15;

        // Rounded rectangle shape
        shape.moveTo(-width/2 + radius, -height/2);
        shape.lineTo(width/2 - radius, -height/2);
        shape.quadraticCurveTo(width/2, -height/2, width/2, -height/2 + radius);
        shape.lineTo(width/2, height/2 - radius);
        shape.quadraticCurveTo(width/2, height/2, width/2 - radius, height/2);
        shape.lineTo(-width/2 + radius, height/2);
        shape.quadraticCurveTo(-width/2, height/2, -width/2, height/2 - radius);
        shape.lineTo(-width/2, -height/2 + radius);
        shape.quadraticCurveTo(-width/2, -height/2, -width/2 + radius, -height/2);

        const extrudeSettings = {
            steps: 2,
            depth: 0.5,
            bevelEnabled: true,
            bevelThickness: 0.08,
            bevelSize: 0.08,
            bevelOffset: 0,
            bevelSegments: 8
        };

        return new THREE.ExtrudeGeometry(shape, extrudeSettings);
    }

    createKeycapMaterial(colorConfig, index) {
        // Custom shader material for premium look
        return new THREE.ShaderMaterial({
            uniforms: {
                time: { value: 0 },
                mainColor: { value: new THREE.Color(colorConfig.main) },
                accentColor: { value: new THREE.Color(colorConfig.accent) },
                lightPosition: { value: new THREE.Vector3(5, 5, 5) },
                viewPosition: { value: this.camera.position }
            },
            vertexShader: `
                varying vec3 vNormal;
                varying vec3 vPosition;
                varying vec2 vUv;

                void main() {
                    vNormal = normalize(normalMatrix * normal);
                    vPosition = (modelMatrix * vec4(position, 1.0)).xyz;
                    vUv = uv;
                    gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0);
                }
            `,
            fragmentShader: `
                uniform float time;
                uniform vec3 mainColor;
                uniform vec3 accentColor;
                uniform vec3 lightPosition;
                uniform vec3 viewPosition;

                varying vec3 vNormal;
                varying vec3 vPosition;
                varying vec2 vUv;

                void main() {
                    // Basic lighting
                    vec3 lightDir = normalize(lightPosition - vPosition);
                    vec3 viewDir = normalize(viewPosition - vPosition);
                    vec3 halfDir = normalize(lightDir + viewDir);

                    // Diffuse
                    float diff = max(dot(vNormal, lightDir), 0.0);

                    // Specular (Blinn-Phong)
                    float spec = pow(max(dot(vNormal, halfDir), 0.0), 64.0);

                    // Fresnel effect
                    float fresnel = pow(1.0 - max(dot(vNormal, viewDir), 0.0), 3.0);

                    // Mix colors based on normal
                    float colorMix = (vNormal.y + 1.0) * 0.5;
                    vec3 baseColor = mix(mainColor, accentColor, colorMix);

                    // Animated shimmer
                    float shimmer = sin(vPosition.x * 10.0 + vPosition.y * 10.0 + time * 2.0) * 0.5 + 0.5;
                    shimmer *= 0.1;

                    // Combine
                    vec3 ambient = baseColor * 0.3;
                    vec3 diffuse = baseColor * diff * 0.7;
                    vec3 specular = vec3(1.0) * spec * 0.5;
                    vec3 rim = accentColor * fresnel * 0.4;

                    vec3 finalColor = ambient + diffuse + specular + rim + shimmer;

                    gl_FragColor = vec4(finalColor, 1.0);
                }
            `,
            side: THREE.DoubleSide
        });
    }

    createKeycaps() {
        const keycapGeometry = this.createKeycapGeometry();

        // Create stack of 5 keycaps
        const stackHeight = 5;
        const spacing = 0.7;
        const startY = -((stackHeight - 1) * spacing) / 2;

        for (let i = 0; i < stackHeight; i++) {
            const colorConfig = this.colors[i % this.colors.length];
            const material = this.createKeycapMaterial(colorConfig, i);
            const keycap = new THREE.Mesh(keycapGeometry, material);

            // Position
            keycap.position.y = startY + i * spacing;
            keycap.position.x = Math.sin(i * 0.3) * 0.2;
            keycap.position.z = Math.cos(i * 0.5) * 0.1;

            // Initial rotation
            keycap.rotation.x = -Math.PI / 2;
            keycap.rotation.z = i * 0.1;

            // Cast and receive shadows
            keycap.castShadow = true;
            keycap.receiveShadow = true;

            // Store original position for animation
            keycap.userData = {
                originalY: keycap.position.y,
                originalRotation: keycap.rotation.z,
                index: i,
                floatOffset: Math.random() * Math.PI * 2,
                floatSpeed: 0.5 + Math.random() * 0.5
            };

            this.keycaps.push(keycap);
            this.scene.add(keycap);
        }
    }

    setupScrollInteraction() {
        // Use GSAP ScrollTrigger for scroll-based animations
        if (typeof ScrollTrigger !== 'undefined') {
            ScrollTrigger.create({
                trigger: '#hero',
                start: 'top top',
                end: 'bottom top',
                onUpdate: (self) => {
                    this.scrollProgress = self.progress;
                }
            });
        }
    }

    onResize() {
        if (!this.container) return;

        const width = this.container.clientWidth;
        const height = this.container.clientHeight;

        this.camera.aspect = width / height;
        this.camera.updateProjectionMatrix();

        this.renderer.setSize(width, height);
        this.renderer.setPixelRatio(Math.min(window.devicePixelRatio, 2));
    }

    onMouseMove(e) {
        const rect = this.container.getBoundingClientRect();
        this.mouse.x = ((e.clientX - rect.left) / rect.width) * 2 - 1;
        this.mouse.y = -((e.clientY - rect.top) / rect.height) * 2 + 1;

        // Update target rotation based on mouse
        this.targetRotation.x = this.mouse.y * 0.3;
        this.targetRotation.y = this.mouse.x * 0.5;
    }

    onMouseLeave() {
        this.targetRotation.x = 0;
        this.targetRotation.y = 0;
    }

    animate() {
        if (!this.isInitialized) return;

        requestAnimationFrame(() => this.animate());

        const elapsedTime = this.clock.getElapsedTime();

        // Smooth rotation interpolation
        this.currentRotation.x += (this.targetRotation.x - this.currentRotation.x) * 0.05;
        this.currentRotation.y += (this.targetRotation.y - this.currentRotation.y) * 0.05;

        // Animate keycaps
        this.keycaps.forEach((keycap, index) => {
            const userData = keycap.userData;

            // Floating animation
            const floatY = Math.sin(elapsedTime * userData.floatSpeed + userData.floatOffset) * 0.05;
            keycap.position.y = userData.originalY + floatY;

            // Rotation based on mouse
            keycap.rotation.x = -Math.PI / 2 + this.currentRotation.x;
            keycap.rotation.y = this.currentRotation.y;

            // Add slight individual rotation
            keycap.rotation.z = userData.originalRotation + Math.sin(elapsedTime * 0.5 + index) * 0.05;

            // Update shader time
            if (keycap.material.uniforms) {
                keycap.material.uniforms.time.value = elapsedTime;
                keycap.material.uniforms.viewPosition.value.copy(this.camera.position);
            }

            // Scroll-based spread animation
            const spreadFactor = this.scrollProgress * 2;
            keycap.position.x = Math.sin(index * 0.3) * 0.2 + (index - 2) * spreadFactor * 0.3;
            keycap.position.z = Math.cos(index * 0.5) * 0.1 - spreadFactor * index * 0.2;
        });

        // Camera breathing effect
        this.camera.position.z = 8 + Math.sin(elapsedTime * 0.3) * 0.1;

        this.renderer.render(this.scene, this.camera);
    }

    destroy() {
        this.isInitialized = false;

        this.keycaps.forEach(keycap => {
            keycap.geometry.dispose();
            keycap.material.dispose();
            this.scene.remove(keycap);
        });

        if (this.renderer) {
            this.renderer.dispose();
        }
    }
}

// Initialize on DOM ready
document.addEventListener('DOMContentLoaded', () => {
    // Delay initialization until after preloader
    setTimeout(() => {
        new KeycapStack();
    }, 200);
});
