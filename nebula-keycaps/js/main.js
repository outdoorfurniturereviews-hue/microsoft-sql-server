/* ============================================
   MAIN APPLICATION
   Core Initialization & Global Handlers
   ============================================ */

class NebulaApp {
    constructor() {
        this.isLoaded = false;
        this.loadProgress = 0;

        this.init();
    }

    init() {
        // Start preloader
        this.initPreloader();

        // Initialize navigation
        this.initNavigation();

        // Initialize forms
        this.initForms();

        // Initialize particles
        this.initHeroParticles();

        // Setup global event listeners
        this.setupEventListeners();
    }

    initPreloader() {
        const preloader = document.getElementById('preloader');
        const progressBar = preloader?.querySelector('.preloader-bar');
        const percentageText = preloader?.querySelector('.preloader-percentage');

        if (!preloader) return;

        // Simulate loading progress
        const images = document.querySelectorAll('img');
        const totalAssets = images.length + 5; // +5 for scripts
        let loadedAssets = 0;

        const updateProgress = () => {
            loadedAssets++;
            this.loadProgress = Math.min((loadedAssets / totalAssets) * 100, 100);

            if (progressBar) {
                progressBar.style.width = `${this.loadProgress}%`;
            }

            if (percentageText) {
                percentageText.textContent = `${Math.round(this.loadProgress)}%`;
            }

            if (this.loadProgress >= 100) {
                this.completePreloader();
            }
        };

        // Track image loading
        images.forEach(img => {
            if (img.complete) {
                updateProgress();
            } else {
                img.addEventListener('load', updateProgress);
                img.addEventListener('error', updateProgress);
            }
        });

        // Simulate script loading
        let scriptProgress = 0;
        const scriptInterval = setInterval(() => {
            scriptProgress++;
            updateProgress();
            if (scriptProgress >= 5) {
                clearInterval(scriptInterval);
            }
        }, 200);

        // Fallback: Complete preloader after max time
        setTimeout(() => {
            if (!this.isLoaded) {
                this.loadProgress = 100;
                if (progressBar) progressBar.style.width = '100%';
                if (percentageText) percentageText.textContent = '100%';
                this.completePreloader();
            }
        }, 3000);
    }

    completePreloader() {
        if (this.isLoaded) return;
        this.isLoaded = true;

        const preloader = document.getElementById('preloader');
        if (!preloader) return;

        // Add loaded class after small delay
        setTimeout(() => {
            preloader.classList.add('loaded');

            // Remove preloader from DOM after animation
            setTimeout(() => {
                preloader.remove();

                // Trigger page entrance animations
                document.body.classList.add('page-loaded');

                // Dispatch custom event
                window.dispatchEvent(new CustomEvent('preloaderComplete'));
            }, 1000);
        }, 500);
    }

    initNavigation() {
        const menuToggle = document.querySelector('.nav-menu-toggle');
        const mobileMenu = document.getElementById('mobile-menu');

        if (menuToggle && mobileMenu) {
            menuToggle.addEventListener('click', () => {
                menuToggle.classList.toggle('active');
                mobileMenu.classList.toggle('active');
                document.body.classList.toggle('no-scroll');
            });

            // Close menu on link click
            const mobileLinks = mobileMenu.querySelectorAll('.mobile-nav-link');
            mobileLinks.forEach(link => {
                link.addEventListener('click', () => {
                    menuToggle.classList.remove('active');
                    mobileMenu.classList.remove('active');
                    document.body.classList.remove('no-scroll');
                });
            });
        }
    }

    initForms() {
        // Newsletter form
        const newsletterForm = document.getElementById('newsletter-form');
        if (newsletterForm) {
            newsletterForm.addEventListener('submit', (e) => {
                e.preventDefault();
                this.handleNewsletterSubmit(newsletterForm);
            });
        }

        // Contact form
        const contactForm = document.getElementById('contact-form');
        if (contactForm) {
            contactForm.addEventListener('submit', (e) => {
                e.preventDefault();
                this.handleContactSubmit(contactForm);
            });
        }

        // Form input animations
        const inputs = document.querySelectorAll('.form-input');
        inputs.forEach(input => {
            input.addEventListener('focus', () => {
                input.parentElement.classList.add('focused');
            });

            input.addEventListener('blur', () => {
                if (!input.value) {
                    input.parentElement.classList.remove('focused');
                }
            });
        });
    }

    handleNewsletterSubmit(form) {
        const btn = form.querySelector('.btn');
        const btnText = btn?.querySelector('.btn-text');
        const originalText = btnText?.textContent;

        if (btnText) {
            btnText.textContent = 'Subscribing...';
        }
        btn?.classList.add('loading');

        // Simulate API call
        setTimeout(() => {
            btnText.textContent = 'Subscribed!';
            btn?.classList.remove('loading');
            btn?.classList.add('success');

            // Reset after delay
            setTimeout(() => {
                btnText.textContent = originalText;
                btn?.classList.remove('success');
                form.reset();
            }, 2000);
        }, 1500);
    }

    handleContactSubmit(form) {
        const btn = form.querySelector('.btn');
        const btnText = btn?.querySelector('.btn-text');
        const originalText = btnText?.textContent;

        if (btnText) {
            btnText.textContent = 'Sending...';
        }
        btn?.classList.add('loading');

        // Simulate API call
        setTimeout(() => {
            btnText.textContent = 'Message Sent!';
            btn?.classList.remove('loading');
            btn?.classList.add('success');

            // Reset after delay
            setTimeout(() => {
                btnText.textContent = originalText;
                btn?.classList.remove('success');
                form.reset();
            }, 2000);
        }, 1500);
    }

    initHeroParticles() {
        const container = document.getElementById('hero-particles');
        if (!container) return;

        // Create floating particles
        const particleCount = 50;

        for (let i = 0; i < particleCount; i++) {
            const particle = document.createElement('div');
            particle.className = 'hero-particle';

            // Random properties
            const size = Math.random() * 4 + 2;
            const x = Math.random() * 100;
            const y = Math.random() * 100;
            const duration = Math.random() * 20 + 10;
            const delay = Math.random() * -20;
            const opacity = Math.random() * 0.5 + 0.2;

            particle.style.cssText = `
                position: absolute;
                width: ${size}px;
                height: ${size}px;
                left: ${x}%;
                top: ${y}%;
                background: radial-gradient(circle, rgba(102, 126, 234, ${opacity}), transparent);
                border-radius: 50%;
                pointer-events: none;
                animation: particle-float ${duration}s ease-in-out ${delay}s infinite;
            `;

            container.appendChild(particle);
        }

        // Add keyframes
        if (!document.getElementById('particle-keyframes')) {
            const style = document.createElement('style');
            style.id = 'particle-keyframes';
            style.textContent = `
                @keyframes particle-float {
                    0%, 100% {
                        transform: translate(0, 0) scale(1);
                        opacity: 0.5;
                    }
                    25% {
                        transform: translate(20px, -30px) scale(1.2);
                        opacity: 0.8;
                    }
                    50% {
                        transform: translate(-10px, 20px) scale(0.8);
                        opacity: 0.3;
                    }
                    75% {
                        transform: translate(15px, 10px) scale(1.1);
                        opacity: 0.6;
                    }
                }
            `;
            document.head.appendChild(style);
        }
    }

    setupEventListeners() {
        // Scroll events for header
        let lastScroll = 0;
        window.addEventListener('scroll', () => {
            const currentScroll = window.pageYOffset;

            // Hide/show header on scroll
            const header = document.getElementById('header');
            if (header) {
                if (currentScroll > lastScroll && currentScroll > 200) {
                    header.style.transform = 'translateY(-100%)';
                } else {
                    header.style.transform = 'translateY(0)';
                }
            }

            lastScroll = currentScroll;
        }, { passive: true });

        // Resize handler
        let resizeTimeout;
        window.addEventListener('resize', () => {
            clearTimeout(resizeTimeout);
            resizeTimeout = setTimeout(() => {
                // Refresh ScrollTrigger on resize
                if (typeof ScrollTrigger !== 'undefined') {
                    ScrollTrigger.refresh();
                }
            }, 250);
        });

        // Visibility change
        document.addEventListener('visibilitychange', () => {
            if (document.hidden) {
                // Pause heavy animations when tab is hidden
                document.body.classList.add('tab-hidden');
            } else {
                document.body.classList.remove('tab-hidden');
            }
        });

        // Keyboard navigation
        document.addEventListener('keydown', (e) => {
            // Escape key closes mobile menu
            if (e.key === 'Escape') {
                const mobileMenu = document.getElementById('mobile-menu');
                const menuToggle = document.querySelector('.nav-menu-toggle');

                if (mobileMenu?.classList.contains('active')) {
                    mobileMenu.classList.remove('active');
                    menuToggle?.classList.remove('active');
                    document.body.classList.remove('no-scroll');
                }
            }
        });

        // Touch device detection
        window.addEventListener('touchstart', function onFirstTouch() {
            document.body.classList.add('touch-device');
            window.removeEventListener('touchstart', onFirstTouch);
        }, { passive: true });
    }
}

// Cart functionality (placeholder)
class Cart {
    constructor() {
        this.items = [];
        this.countElement = document.querySelector('.cart-count');
        this.init();
    }

    init() {
        // Load cart from localStorage
        const savedCart = localStorage.getItem('nebula-cart');
        if (savedCart) {
            this.items = JSON.parse(savedCart);
            this.updateCount();
        }
    }

    addItem(item) {
        this.items.push(item);
        this.save();
        this.updateCount();
    }

    removeItem(index) {
        this.items.splice(index, 1);
        this.save();
        this.updateCount();
    }

    save() {
        localStorage.setItem('nebula-cart', JSON.stringify(this.items));
    }

    updateCount() {
        if (this.countElement) {
            this.countElement.textContent = this.items.length;
        }
    }

    getTotal() {
        return this.items.reduce((sum, item) => sum + item.price, 0);
    }
}

// Performance monitoring
class PerformanceMonitor {
    constructor() {
        this.init();
    }

    init() {
        // Log performance metrics
        if ('performance' in window) {
            window.addEventListener('load', () => {
                setTimeout(() => {
                    const perfData = performance.getEntriesByType('navigation')[0];
                    if (perfData) {
                        console.log('Page Load Metrics:', {
                            DNS: perfData.domainLookupEnd - perfData.domainLookupStart,
                            TLS: perfData.connectEnd - perfData.secureConnectionStart,
                            TTFB: perfData.responseStart - perfData.requestStart,
                            Download: perfData.responseEnd - perfData.responseStart,
                            DOMParsing: perfData.domComplete - perfData.domInteractive,
                            TotalLoad: perfData.loadEventEnd - perfData.navigationStart
                        });
                    }
                }, 0);
            });
        }

        // Monitor frame rate
        this.monitorFPS();
    }

    monitorFPS() {
        let lastTime = performance.now();
        let frames = 0;

        const checkFPS = () => {
            frames++;
            const now = performance.now();

            if (now - lastTime >= 1000) {
                // Log FPS every second (only in development)
                // console.log('FPS:', frames);
                frames = 0;
                lastTime = now;
            }

            requestAnimationFrame(checkFPS);
        };

        requestAnimationFrame(checkFPS);
    }
}

// Initialize everything when DOM is ready
document.addEventListener('DOMContentLoaded', () => {
    window.NebulaApp = new NebulaApp();
    window.Cart = new Cart();

    // Performance monitoring in development
    if (window.location.hostname === 'localhost' || window.location.hostname === '127.0.0.1') {
        new PerformanceMonitor();
    }
});

// Service Worker registration (for PWA support)
if ('serviceWorker' in navigator) {
    window.addEventListener('load', () => {
        // navigator.serviceWorker.register('/sw.js').catch(() => {});
    });
}
