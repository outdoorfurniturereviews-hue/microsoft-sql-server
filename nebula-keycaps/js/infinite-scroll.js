/* ============================================
   INFINITE SCROLL GALLERY
   Ultra-Fluid Seamless Scroll Animation
   ============================================ */

class InfiniteScrollGallery {
    constructor() {
        this.container = document.getElementById('infinite-scroll');
        if (!this.container) return;

        this.tracks = this.container.querySelectorAll('.scroll-track');
        this.animations = [];
        this.isVisible = false;
        this.isPaused = false;

        this.init();
    }

    init() {
        // Clone content for seamless loop
        this.tracks.forEach(track => {
            const content = track.querySelector('.scroll-content');
            if (!content) return;

            // Clone all items
            const items = content.querySelectorAll('.gallery-item');
            items.forEach(item => {
                const clone = item.cloneNode(true);
                content.appendChild(clone);
            });
        });

        // Setup GSAP animations
        this.setupAnimations();

        // Setup intersection observer for performance
        this.setupIntersectionObserver();

        // Setup hover interactions
        this.setupHoverInteractions();

        // Setup scroll-based speed modulation
        this.setupScrollSpeedModulation();
    }

    setupAnimations() {
        this.tracks.forEach((track, index) => {
            const content = track.querySelector('.scroll-content');
            if (!content) return;

            const direction = track.dataset.direction || 'left';
            const speed = parseFloat(track.dataset.speed) || 0.5;
            const baseSpeed = 50; // seconds for one complete loop

            // Calculate total width
            const items = content.querySelectorAll('.gallery-item');
            let totalWidth = 0;
            items.forEach((item, i) => {
                if (i < items.length / 2) {
                    totalWidth += item.offsetWidth + 16; // 16px gap
                }
            });

            // Create infinite animation
            const tl = gsap.timeline({
                repeat: -1,
                defaults: {
                    ease: 'none'
                }
            });

            if (direction === 'left') {
                tl.fromTo(content,
                    { x: 0 },
                    { x: -totalWidth, duration: baseSpeed / speed }
                );
            } else {
                tl.fromTo(content,
                    { x: -totalWidth },
                    { x: 0, duration: baseSpeed / speed }
                );
            }

            this.animations.push({
                timeline: tl,
                track: track,
                content: content,
                baseSpeed: speed,
                direction: direction
            });
        });
    }

    setupIntersectionObserver() {
        const observer = new IntersectionObserver((entries) => {
            entries.forEach(entry => {
                if (entry.isIntersecting) {
                    this.isVisible = true;
                    this.playAll();
                } else {
                    this.isVisible = false;
                    this.pauseAll();
                }
            });
        }, {
            threshold: 0.1,
            rootMargin: '100px'
        });

        observer.observe(this.container);
    }

    setupHoverInteractions() {
        // Pause on hover for individual tracks
        this.tracks.forEach((track, index) => {
            const items = track.querySelectorAll('.gallery-item');

            items.forEach(item => {
                item.addEventListener('mouseenter', () => {
                    // Slow down this track
                    const anim = this.animations[index];
                    if (anim) {
                        gsap.to(anim.timeline, {
                            timeScale: 0.2,
                            duration: 0.5,
                            ease: 'power2.out'
                        });
                    }

                    // Scale up the hovered item
                    gsap.to(item, {
                        scale: 1.05,
                        zIndex: 10,
                        duration: 0.3,
                        ease: 'power2.out'
                    });
                });

                item.addEventListener('mouseleave', () => {
                    // Resume normal speed
                    const anim = this.animations[index];
                    if (anim) {
                        gsap.to(anim.timeline, {
                            timeScale: 1,
                            duration: 0.5,
                            ease: 'power2.out'
                        });
                    }

                    // Reset item scale
                    gsap.to(item, {
                        scale: 1,
                        zIndex: 1,
                        duration: 0.3,
                        ease: 'power2.out'
                    });
                });
            });
        });

        // Global container hover
        this.container.addEventListener('mouseenter', () => {
            if (this.isPaused) return;

            // Slightly slow all tracks
            this.animations.forEach(anim => {
                gsap.to(anim.timeline, {
                    timeScale: 0.7,
                    duration: 0.3,
                    ease: 'power2.out'
                });
            });
        });

        this.container.addEventListener('mouseleave', () => {
            if (this.isPaused) return;

            // Resume normal speed
            this.animations.forEach(anim => {
                gsap.to(anim.timeline, {
                    timeScale: 1,
                    duration: 0.3,
                    ease: 'power2.out'
                });
            });
        });
    }

    setupScrollSpeedModulation() {
        // Modulate speed based on scroll velocity
        if (typeof ScrollTrigger !== 'undefined') {
            let lastScrollTop = 0;
            let velocity = 0;

            ScrollTrigger.create({
                trigger: this.container,
                start: 'top bottom',
                end: 'bottom top',
                onUpdate: (self) => {
                    const currentScrollTop = window.pageYOffset;
                    velocity = Math.abs(currentScrollTop - lastScrollTop);
                    lastScrollTop = currentScrollTop;

                    // Speed up animations based on scroll velocity
                    const speedMultiplier = 1 + Math.min(velocity * 0.02, 2);

                    this.animations.forEach(anim => {
                        gsap.to(anim.timeline, {
                            timeScale: speedMultiplier,
                            duration: 0.1,
                            overwrite: 'auto'
                        });
                    });
                }
            });
        }
    }

    playAll() {
        this.animations.forEach(anim => {
            anim.timeline.play();
        });
    }

    pauseAll() {
        this.animations.forEach(anim => {
            anim.timeline.pause();
        });
    }

    destroy() {
        this.animations.forEach(anim => {
            anim.timeline.kill();
        });
        this.animations = [];
    }
}

// Additional: Horizontal Scroll for Featured Section
class HorizontalScrollSection {
    constructor() {
        this.wrapper = document.querySelector('.featured-track-wrapper');
        this.track = document.getElementById('featured-track');

        if (!this.wrapper || !this.track) return;

        this.init();
    }

    init() {
        // Calculate total scroll distance
        const totalWidth = this.track.scrollWidth - this.wrapper.clientWidth;

        // Create horizontal scroll animation
        gsap.to(this.track, {
            x: -totalWidth,
            ease: 'none',
            scrollTrigger: {
                trigger: '.featured',
                start: 'top top',
                end: () => `+=${totalWidth}`,
                pin: true,
                scrub: 1,
                invalidateOnRefresh: true,
                anticipatePin: 1
            }
        });

        // Parallax effect on individual cards
        const cards = this.track.querySelectorAll('.featured-card');
        cards.forEach((card, index) => {
            const speed = parseFloat(card.dataset.speed) || 1;

            gsap.to(card, {
                y: (1 - speed) * 100,
                ease: 'none',
                scrollTrigger: {
                    trigger: '.featured',
                    start: 'top top',
                    end: () => `+=${totalWidth}`,
                    scrub: 1
                }
            });
        });
    }
}

// Initialize on DOM ready
document.addEventListener('DOMContentLoaded', () => {
    // Wait for everything to load
    window.addEventListener('load', () => {
        new InfiniteScrollGallery();
        new HorizontalScrollSection();
    });
});
