/* ============================================
   CUSTOM CURSOR
   Premium Interactive Cursor Experience
   ============================================ */

class CustomCursor {
    constructor() {
        this.cursor = {
            dot: document.querySelector('.cursor-dot'),
            outline: document.querySelector('.cursor-outline'),
            glow: document.querySelector('.cursor-glow')
        };

        this.pos = { x: 0, y: 0 };
        this.mouse = { x: 0, y: 0 };
        this.speed = 0.15;
        this.isHovering = false;
        this.isVisible = false;

        // Check if device supports hover
        if (window.matchMedia('(hover: hover) and (pointer: fine)').matches) {
            this.init();
        } else {
            // Hide cursor on touch devices
            document.querySelector('.cursor-wrapper').style.display = 'none';
        }
    }

    init() {
        // Track mouse position
        document.addEventListener('mousemove', (e) => {
            this.mouse.x = e.clientX;
            this.mouse.y = e.clientY;

            if (!this.isVisible) {
                this.isVisible = true;
                gsap.to([this.cursor.dot, this.cursor.outline, this.cursor.glow], {
                    opacity: 1,
                    duration: 0.3
                });
            }
        });

        // Mouse leave document
        document.addEventListener('mouseleave', () => {
            this.isVisible = false;
            gsap.to([this.cursor.dot, this.cursor.outline, this.cursor.glow], {
                opacity: 0,
                duration: 0.3
            });
        });

        // Mouse enter document
        document.addEventListener('mouseenter', () => {
            this.isVisible = true;
            gsap.to([this.cursor.dot, this.cursor.outline, this.cursor.glow], {
                opacity: 1,
                duration: 0.3
            });
        });

        // Mouse down
        document.addEventListener('mousedown', () => {
            document.body.classList.add('cursor-click');
        });

        // Mouse up
        document.addEventListener('mouseup', () => {
            document.body.classList.remove('cursor-click');
        });

        // Setup hover targets
        this.setupHoverTargets();

        // Start animation loop
        this.animate();
    }

    setupHoverTargets() {
        const hoverTargets = document.querySelectorAll(`
            a, button,
            .nav-link,
            .btn,
            .featured-card,
            .collection-item,
            .gallery-item,
            .social-link,
            .testimonial-card,
            input, textarea, select
        `);

        hoverTargets.forEach(target => {
            target.addEventListener('mouseenter', () => {
                document.body.classList.add('cursor-hover');
                this.isHovering = true;
            });

            target.addEventListener('mouseleave', () => {
                document.body.classList.remove('cursor-hover');
                this.isHovering = false;
            });
        });
    }

    animate() {
        // Smooth interpolation for cursor movement
        this.pos.x += (this.mouse.x - this.pos.x) * this.speed;
        this.pos.y += (this.mouse.y - this.pos.y) * this.speed;

        // Update cursor positions
        if (this.cursor.dot) {
            this.cursor.dot.style.left = `${this.mouse.x}px`;
            this.cursor.dot.style.top = `${this.mouse.y}px`;
        }

        if (this.cursor.outline) {
            this.cursor.outline.style.left = `${this.pos.x}px`;
            this.cursor.outline.style.top = `${this.pos.y}px`;
        }

        if (this.cursor.glow) {
            this.cursor.glow.style.left = `${this.pos.x}px`;
            this.cursor.glow.style.top = `${this.pos.y}px`;
        }

        requestAnimationFrame(() => this.animate());
    }
}

// Initialize cursor
document.addEventListener('DOMContentLoaded', () => {
    new CustomCursor();
});
