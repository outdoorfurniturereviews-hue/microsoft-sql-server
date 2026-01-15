/* ============================================
   SMOOTH SCROLL - Lenis Implementation
   Ultra-Fluid Scrolling Experience
   ============================================ */

class SmoothScroll {
    constructor() {
        this.lenis = null;
        this.rafId = null;
        this.isInitialized = false;

        this.init();
    }

    init() {
        // Initialize Lenis
        this.lenis = new Lenis({
            duration: 1.2,
            easing: (t) => Math.min(1, 1.001 - Math.pow(2, -10 * t)),
            direction: 'vertical',
            gestureDirection: 'vertical',
            smooth: true,
            smoothTouch: false,
            touchMultiplier: 2,
            infinite: false,
        });

        // Connect to GSAP ScrollTrigger
        this.lenis.on('scroll', ScrollTrigger.update);

        // Add Lenis's RAF to GSAP's ticker
        gsap.ticker.add((time) => {
            this.lenis.raf(time * 1000);
        });

        // Disable GSAP's built-in lag smoothing
        gsap.ticker.lagSmoothing(0);

        this.isInitialized = true;

        // Setup scroll-triggered header
        this.setupHeaderScroll();

        // Setup anchor links
        this.setupAnchorLinks();
    }

    setupHeaderScroll() {
        const header = document.getElementById('header');
        if (!header) return;

        this.lenis.on('scroll', ({ scroll }) => {
            if (scroll > 100) {
                header.classList.add('scrolled');
            } else {
                header.classList.remove('scrolled');
            }
        });
    }

    setupAnchorLinks() {
        document.querySelectorAll('a[href^="#"]').forEach(anchor => {
            anchor.addEventListener('click', (e) => {
                const href = anchor.getAttribute('href');
                if (href === '#') return;

                e.preventDefault();
                const target = document.querySelector(href);

                if (target) {
                    this.lenis.scrollTo(target, {
                        offset: -100,
                        duration: 1.5,
                        easing: (t) => Math.min(1, 1.001 - Math.pow(2, -10 * t))
                    });

                    // Close mobile menu if open
                    const mobileMenu = document.getElementById('mobile-menu');
                    const menuToggle = document.querySelector('.nav-menu-toggle');
                    if (mobileMenu && mobileMenu.classList.contains('active')) {
                        mobileMenu.classList.remove('active');
                        menuToggle.classList.remove('active');
                        document.body.classList.remove('no-scroll');
                    }
                }
            });
        });
    }

    scrollTo(target, options = {}) {
        if (this.lenis) {
            this.lenis.scrollTo(target, options);
        }
    }

    start() {
        if (this.lenis) {
            this.lenis.start();
        }
    }

    stop() {
        if (this.lenis) {
            this.lenis.stop();
        }
    }

    destroy() {
        if (this.lenis) {
            this.lenis.destroy();
            this.lenis = null;
        }
        if (this.rafId) {
            cancelAnimationFrame(this.rafId);
        }
    }
}

// Initialize on DOM ready
let smoothScroll;

document.addEventListener('DOMContentLoaded', () => {
    smoothScroll = new SmoothScroll();
});

// Export for use in other modules
window.SmoothScroll = SmoothScroll;
window.getSmoothScroll = () => smoothScroll;
