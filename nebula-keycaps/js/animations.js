/* ============================================
   GSAP ANIMATIONS
   Premium Scroll-Triggered Animations
   ============================================ */

class PageAnimations {
    constructor() {
        this.init();
    }

    init() {
        // Register GSAP plugins
        gsap.registerPlugin(ScrollTrigger);

        // Initialize all animations
        this.heroAnimations();
        this.sectionRevealAnimations();
        this.collectionsAnimations();
        this.aboutAnimations();
        this.testimonialsAnimations();
        this.contactAnimations();
        this.parallaxEffects();
        this.magneticButtons();
        this.textSplitAnimations();
        this.counterAnimations();
    }

    heroAnimations() {
        const hero = document.querySelector('.hero');
        if (!hero) return;

        const tl = gsap.timeline({
            defaults: {
                ease: 'power4.out'
            }
        });

        // Badge animation
        tl.to('.hero-badge', {
            opacity: 1,
            y: 0,
            duration: 0.8
        });

        // Title words animation (staggered)
        tl.to('.title-word', {
            opacity: 1,
            y: 0,
            duration: 1,
            stagger: 0.1
        }, '-=0.4');

        // Description
        tl.to('.hero-description', {
            opacity: 1,
            y: 0,
            duration: 0.8
        }, '-=0.6');

        // CTA buttons
        tl.to('.hero-cta-group', {
            opacity: 1,
            y: 0,
            duration: 0.8
        }, '-=0.5');

        // Scroll indicator
        tl.to('.scroll-indicator', {
            opacity: 1,
            duration: 0.6
        }, '-=0.3');

        // Hero visual parallax on scroll
        gsap.to('.hero-visual', {
            yPercent: 30,
            ease: 'none',
            scrollTrigger: {
                trigger: '.hero',
                start: 'top top',
                end: 'bottom top',
                scrub: true
            }
        });

        // Hero content parallax
        gsap.to('.hero-text-wrapper', {
            yPercent: 20,
            opacity: 0,
            ease: 'none',
            scrollTrigger: {
                trigger: '.hero',
                start: 'center center',
                end: 'bottom top',
                scrub: true
            }
        });
    }

    sectionRevealAnimations() {
        // Animate all section labels
        gsap.utils.toArray('.section-label').forEach(label => {
            gsap.from(label, {
                opacity: 0,
                x: -30,
                duration: 0.8,
                ease: 'power3.out',
                scrollTrigger: {
                    trigger: label,
                    start: 'top 85%',
                    toggleActions: 'play none none reverse'
                }
            });
        });

        // Animate title reveals
        gsap.utils.toArray('.title-reveal').forEach(title => {
            gsap.from(title, {
                opacity: 0,
                y: 50,
                duration: 1,
                ease: 'power3.out',
                scrollTrigger: {
                    trigger: title,
                    start: 'top 85%',
                    toggleActions: 'play none none reverse'
                }
            });
        });

        // Section descriptions
        gsap.utils.toArray('.section-description').forEach(desc => {
            gsap.from(desc, {
                opacity: 0,
                y: 30,
                duration: 0.8,
                ease: 'power3.out',
                scrollTrigger: {
                    trigger: desc,
                    start: 'top 85%',
                    toggleActions: 'play none none reverse'
                }
            });
        });
    }

    collectionsAnimations() {
        const collectionsGrid = document.querySelector('.collections-grid');
        if (!collectionsGrid) return;

        const items = collectionsGrid.querySelectorAll('.collection-item');

        gsap.from(items, {
            opacity: 0,
            y: 60,
            scale: 0.95,
            duration: 0.8,
            stagger: {
                amount: 0.4,
                from: 'start'
            },
            ease: 'power3.out',
            scrollTrigger: {
                trigger: collectionsGrid,
                start: 'top 75%',
                toggleActions: 'play none none reverse'
            }
        });

        // Mouse move effect on collection items
        items.forEach(item => {
            item.addEventListener('mousemove', (e) => {
                const rect = item.getBoundingClientRect();
                const x = ((e.clientX - rect.left) / rect.width) * 100;
                const y = ((e.clientY - rect.top) / rect.height) * 100;

                item.style.setProperty('--mouse-x', `${x}%`);
                item.style.setProperty('--mouse-y', `${y}%`);
            });
        });
    }

    aboutAnimations() {
        const aboutSection = document.querySelector('.about');
        if (!aboutSection) return;

        // Image stack animation
        const images = aboutSection.querySelectorAll('.about-image');
        gsap.from(images, {
            opacity: 0,
            scale: 0.8,
            y: 50,
            rotation: -5,
            duration: 1,
            stagger: 0.2,
            ease: 'power3.out',
            scrollTrigger: {
                trigger: '.about-visual',
                start: 'top 75%',
                toggleActions: 'play none none reverse'
            }
        });

        // Floating elements animation
        const floatingElements = aboutSection.querySelectorAll('.floating-element');
        floatingElements.forEach((el, index) => {
            gsap.from(el, {
                opacity: 0,
                scale: 0,
                duration: 1,
                delay: 0.3 + index * 0.1,
                ease: 'elastic.out(1, 0.5)',
                scrollTrigger: {
                    trigger: '.about-visual',
                    start: 'top 75%',
                    toggleActions: 'play none none reverse'
                }
            });
        });

        // Stats animation
        const stats = aboutSection.querySelectorAll('.stat-item');
        gsap.from(stats, {
            opacity: 0,
            y: 40,
            duration: 0.8,
            stagger: 0.1,
            ease: 'power3.out',
            scrollTrigger: {
                trigger: '.about-stats',
                start: 'top 85%',
                toggleActions: 'play none none reverse'
            }
        });
    }

    testimonialsAnimations() {
        const testimonials = document.querySelector('.testimonials');
        if (!testimonials) return;

        const cards = testimonials.querySelectorAll('.testimonial-card');

        gsap.from(cards, {
            opacity: 0,
            x: 100,
            duration: 0.8,
            stagger: 0.15,
            ease: 'power3.out',
            scrollTrigger: {
                trigger: '.testimonial-track',
                start: 'top 80%',
                toggleActions: 'play none none reverse'
            }
        });
    }

    contactAnimations() {
        const contact = document.querySelector('.contact');
        if (!contact) return;

        // Contact info animation
        gsap.from('.contact-info > *', {
            opacity: 0,
            x: -40,
            duration: 0.8,
            stagger: 0.1,
            ease: 'power3.out',
            scrollTrigger: {
                trigger: '.contact-info',
                start: 'top 75%',
                toggleActions: 'play none none reverse'
            }
        });

        // Form animation
        gsap.from('.contact-form-wrapper', {
            opacity: 0,
            x: 40,
            duration: 0.8,
            ease: 'power3.out',
            scrollTrigger: {
                trigger: '.contact-form-wrapper',
                start: 'top 75%',
                toggleActions: 'play none none reverse'
            }
        });

        // Form fields stagger
        gsap.from('.contact-form .form-group', {
            opacity: 0,
            y: 20,
            duration: 0.6,
            stagger: 0.1,
            ease: 'power3.out',
            scrollTrigger: {
                trigger: '.contact-form',
                start: 'top 75%',
                toggleActions: 'play none none reverse'
            }
        });
    }

    parallaxEffects() {
        // Parallax backgrounds
        gsap.utils.toArray('[data-parallax]').forEach(element => {
            const speed = element.dataset.parallax || 0.5;

            gsap.to(element, {
                yPercent: 100 * speed,
                ease: 'none',
                scrollTrigger: {
                    trigger: element,
                    start: 'top bottom',
                    end: 'bottom top',
                    scrub: true
                }
            });
        });

        // Newsletter gradient parallax
        const newsletterGradient = document.querySelector('.newsletter-gradient');
        if (newsletterGradient) {
            gsap.to(newsletterGradient, {
                scale: 1.3,
                rotation: 180,
                ease: 'none',
                scrollTrigger: {
                    trigger: '.newsletter',
                    start: 'top bottom',
                    end: 'bottom top',
                    scrub: true
                }
            });
        }
    }

    magneticButtons() {
        const buttons = document.querySelectorAll('.btn');

        buttons.forEach(button => {
            button.addEventListener('mousemove', (e) => {
                const rect = button.getBoundingClientRect();
                const x = e.clientX - rect.left - rect.width / 2;
                const y = e.clientY - rect.top - rect.height / 2;

                gsap.to(button, {
                    x: x * 0.3,
                    y: y * 0.3,
                    duration: 0.3,
                    ease: 'power2.out'
                });
            });

            button.addEventListener('mouseleave', () => {
                gsap.to(button, {
                    x: 0,
                    y: 0,
                    duration: 0.5,
                    ease: 'elastic.out(1, 0.3)'
                });
            });
        });
    }

    textSplitAnimations() {
        // This would work with SplitType library for character-level animations
        // For now, we use word-level animations

        const heroTitle = document.querySelector('.hero-title');
        if (!heroTitle) return;

        const words = heroTitle.querySelectorAll('.title-word');

        // Create staggered entrance
        words.forEach((word, index) => {
            const chars = word.textContent.split('');
            word.innerHTML = '';

            chars.forEach((char, charIndex) => {
                const span = document.createElement('span');
                span.className = 'char';
                span.textContent = char === ' ' ? '\u00A0' : char;
                span.style.display = 'inline-block';
                span.style.opacity = '0';
                span.style.transform = 'translateY(100%)';
                word.appendChild(span);
            });

            // Animate characters
            const charElements = word.querySelectorAll('.char');
            gsap.to(charElements, {
                opacity: 1,
                y: 0,
                duration: 0.6,
                stagger: 0.02,
                delay: 0.5 + index * 0.2,
                ease: 'power3.out'
            });
        });
    }

    counterAnimations() {
        const counters = document.querySelectorAll('.stat-number[data-count]');

        counters.forEach(counter => {
            const target = parseInt(counter.dataset.count);

            gsap.to(counter, {
                innerHTML: target,
                duration: 2,
                ease: 'power2.out',
                snap: { innerHTML: 1 },
                scrollTrigger: {
                    trigger: counter,
                    start: 'top 85%',
                    toggleActions: 'play none none reverse'
                }
            });
        });
    }
}

// Initialize animations after preloader
window.addEventListener('load', () => {
    // Wait for preloader to complete
    setTimeout(() => {
        new PageAnimations();
    }, 100);
});
