// ============================================================================
// E-Commerce Sales Analytics Dashboard — Application Logic
// ============================================================================
// Chart.js visualizations with premium styling and animations.
// ============================================================================

document.addEventListener('DOMContentLoaded', () => {
    initKPICounters();
    initCharts();
    initChartToggle();
});

// ============================================================================
// Color Palette
// ============================================================================
const COLORS = {
    indigo:  { main: '#6366f1', light: 'rgba(99, 102, 241, 0.2)', border: 'rgba(99, 102, 241, 0.6)' },
    violet:  { main: '#8b5cf6', light: 'rgba(139, 92, 246, 0.2)', border: 'rgba(139, 92, 246, 0.6)' },
    cyan:    { main: '#06b6d4', light: 'rgba(6, 182, 212, 0.2)', border: 'rgba(6, 182, 212, 0.6)' },
    emerald: { main: '#10b981', light: 'rgba(16, 185, 129, 0.2)', border: 'rgba(16, 185, 129, 0.6)' },
    amber:   { main: '#f59e0b', light: 'rgba(245, 158, 11, 0.2)', border: 'rgba(245, 158, 11, 0.6)' },
    rose:    { main: '#f43f5e', light: 'rgba(244, 63, 94, 0.2)', border: 'rgba(244, 63, 94, 0.6)' },
    pink:    { main: '#ec4899', light: 'rgba(236, 72, 153, 0.2)', border: 'rgba(236, 72, 153, 0.6)' },
    sky:     { main: '#0ea5e9', light: 'rgba(14, 165, 233, 0.2)', border: 'rgba(14, 165, 233, 0.6)' }
};

const CHART_COLORS = [
    COLORS.indigo.main, COLORS.cyan.main, COLORS.violet.main, COLORS.emerald.main,
    COLORS.amber.main, COLORS.rose.main, COLORS.pink.main, COLORS.sky.main
];

const CHART_BG_COLORS = [
    COLORS.indigo.light, COLORS.cyan.light, COLORS.violet.light, COLORS.emerald.light,
    COLORS.amber.light, COLORS.rose.light, COLORS.pink.light, COLORS.sky.light
];

// ============================================================================
// Global Chart.js Defaults
// ============================================================================
Chart.defaults.color = '#94a3b8';
Chart.defaults.borderColor = 'rgba(99, 102, 241, 0.08)';
Chart.defaults.font.family = "'Inter', sans-serif";
Chart.defaults.font.size = 12;
Chart.defaults.plugins.legend.labels.usePointStyle = true;
Chart.defaults.plugins.legend.labels.pointStyleWidth = 10;
Chart.defaults.plugins.legend.labels.padding = 16;
Chart.defaults.plugins.tooltip.backgroundColor = 'rgba(15, 23, 42, 0.95)';
Chart.defaults.plugins.tooltip.titleColor = '#f1f5f9';
Chart.defaults.plugins.tooltip.bodyColor = '#cbd5e1';
Chart.defaults.plugins.tooltip.borderColor = 'rgba(99, 102, 241, 0.3)';
Chart.defaults.plugins.tooltip.borderWidth = 1;
Chart.defaults.plugins.tooltip.cornerRadius = 10;
Chart.defaults.plugins.tooltip.padding = 12;
Chart.defaults.plugins.tooltip.displayColors = true;
Chart.defaults.plugins.tooltip.boxPadding = 4;
Chart.defaults.animation.duration = 1200;
Chart.defaults.animation.easing = 'easeOutQuart';

// ============================================================================
// KPI Counter Animation
// ============================================================================
function initKPICounters() {
    const kpiValues = document.querySelectorAll('.kpi-value');
    const observer = new IntersectionObserver((entries) => {
        entries.forEach(entry => {
            if (entry.isIntersecting) {
                animateCounter(entry.target);
                observer.unobserve(entry.target);
            }
        });
    }, { threshold: 0.5 });

    kpiValues.forEach(el => observer.observe(el));
}

function animateCounter(element) {
    const target = parseInt(element.dataset.target);
    const prefix = element.dataset.prefix || '';
    const suffix = element.dataset.suffix || '';
    const duration = 1800;
    const start = performance.now();

    function update(now) {
        const elapsed = now - start;
        const progress = Math.min(elapsed / duration, 1);
        const eased = 1 - Math.pow(1 - progress, 4); // easeOutQuart
        const current = Math.floor(eased * target);
        
        if (prefix === '$') {
            element.textContent = '$' + current.toLocaleString();
        } else if (suffix === '%') {
            element.textContent = current + '%';
        } else {
            element.textContent = prefix + current.toLocaleString() + suffix;
        }

        if (progress < 1) {
            requestAnimationFrame(update);
        }
    }
    requestAnimationFrame(update);
}

// ============================================================================
// Chart Initialization
// ============================================================================
let revenueTrendChart;

function initCharts() {
    createRevenueTrendChart();
    createCategoryChart();
    createTopProductsChart();
    createGeographicChart();
    createSegmentsChart();
    createPaymentChart();
    createDayOfWeekChart();
    createQuarterlyChart();
}

// 1. Revenue Trend (Area + Line)
function createRevenueTrendChart() {
    const ctx = document.getElementById('revenueTrendChart').getContext('2d');
    const data = DashboardData.monthlyRevenue;
    const labels = data.map(d => `${d.month} ${d.year}`);
    
    const revenueGrad = ctx.createLinearGradient(0, 0, 0, 320);
    revenueGrad.addColorStop(0, 'rgba(99, 102, 241, 0.3)');
    revenueGrad.addColorStop(1, 'rgba(99, 102, 241, 0.01)');

    const profitGrad = ctx.createLinearGradient(0, 0, 0, 320);
    profitGrad.addColorStop(0, 'rgba(16, 185, 129, 0.25)');
    profitGrad.addColorStop(1, 'rgba(16, 185, 129, 0.01)');

    revenueTrendChart = new Chart(ctx, {
        type: 'line',
        data: {
            labels,
            datasets: [
                {
                    label: 'Revenue',
                    data: data.map(d => d.revenue),
                    borderColor: COLORS.indigo.main,
                    backgroundColor: revenueGrad,
                    fill: true,
                    tension: 0.4,
                    borderWidth: 2.5,
                    pointRadius: 0,
                    pointHoverRadius: 6,
                    pointHoverBackgroundColor: COLORS.indigo.main,
                    pointHoverBorderColor: '#fff',
                    pointHoverBorderWidth: 2
                },
                {
                    label: 'Profit',
                    data: data.map(d => d.profit),
                    borderColor: COLORS.emerald.main,
                    backgroundColor: profitGrad,
                    fill: true,
                    tension: 0.4,
                    borderWidth: 2,
                    pointRadius: 0,
                    pointHoverRadius: 5,
                    pointHoverBackgroundColor: COLORS.emerald.main,
                    pointHoverBorderColor: '#fff',
                    pointHoverBorderWidth: 2
                }
            ]
        },
        options: {
            responsive: true,
            maintainAspectRatio: false,
            interaction: { mode: 'index', intersect: false },
            plugins: {
                legend: { position: 'top', align: 'end' },
                tooltip: {
                    callbacks: {
                        label: ctx => `${ctx.dataset.label}: $${ctx.parsed.y.toLocaleString()}`
                    }
                }
            },
            scales: {
                x: {
                    grid: { display: false },
                    ticks: { maxRotation: 45, font: { size: 10 } }
                },
                y: {
                    grid: { color: 'rgba(99, 102, 241, 0.06)' },
                    ticks: {
                        callback: v => '$' + (v / 1000).toFixed(0) + 'K'
                    }
                }
            }
        }
    });
}

// 2. Category Doughnut
function createCategoryChart() {
    const ctx = document.getElementById('categoryChart').getContext('2d');
    const data = DashboardData.categoryRevenue;

    new Chart(ctx, {
        type: 'doughnut',
        data: {
            labels: data.map(d => d.category),
            datasets: [{
                data: data.map(d => d.revenue),
                backgroundColor: CHART_COLORS,
                borderColor: 'rgba(10, 14, 26, 0.8)',
                borderWidth: 3,
                hoverOffset: 8
            }]
        },
        options: {
            responsive: true,
            maintainAspectRatio: false,
            cutout: '62%',
            plugins: {
                legend: {
                    position: 'right',
                    labels: { font: { size: 11 }, padding: 12 }
                },
                tooltip: {
                    callbacks: {
                        label: ctx => {
                            const val = ctx.parsed;
                            const total = ctx.dataset.data.reduce((a, b) => a + b, 0);
                            const pct = ((val / total) * 100).toFixed(1);
                            return `${ctx.label}: $${val.toLocaleString()} (${pct}%)`;
                        }
                    }
                }
            }
        }
    });
}

// 3. Top Products (Horizontal Bar)
function createTopProductsChart() {
    const ctx = document.getElementById('topProductsChart').getContext('2d');
    const data = DashboardData.topProducts;

    new Chart(ctx, {
        type: 'bar',
        data: {
            labels: data.map(d => d.name.length > 30 ? d.name.slice(0, 28) + '…' : d.name),
            datasets: [{
                label: 'Revenue',
                data: data.map(d => d.revenue),
                backgroundColor: CHART_COLORS.map(c => c + '55'),
                borderColor: CHART_COLORS,
                borderWidth: 1.5,
                borderRadius: 6,
                borderSkipped: false
            }]
        },
        options: {
            responsive: true,
            maintainAspectRatio: false,
            indexAxis: 'y',
            plugins: {
                legend: { display: false },
                tooltip: {
                    callbacks: {
                        label: ctx => `Revenue: $${ctx.parsed.x.toLocaleString()}`
                    }
                }
            },
            scales: {
                x: {
                    grid: { color: 'rgba(99, 102, 241, 0.06)' },
                    ticks: { callback: v => '$' + (v / 1000).toFixed(0) + 'K' }
                },
                y: {
                    grid: { display: false },
                    ticks: { font: { size: 10 } }
                }
            }
        }
    });
}

// 4. Geographic Revenue
function createGeographicChart() {
    const ctx = document.getElementById('geographicChart').getContext('2d');
    const data = DashboardData.regionRevenue;

    new Chart(ctx, {
        type: 'bar',
        data: {
            labels: data.map(d => d.region),
            datasets: [
                {
                    label: 'Revenue',
                    data: data.map(d => d.revenue),
                    backgroundColor: [
                        COLORS.indigo.light, COLORS.cyan.light, COLORS.violet.light, COLORS.emerald.light
                    ],
                    borderColor: [
                        COLORS.indigo.main, COLORS.cyan.main, COLORS.violet.main, COLORS.emerald.main
                    ],
                    borderWidth: 1.5,
                    borderRadius: 8,
                    borderSkipped: false
                }
            ]
        },
        options: {
            responsive: true,
            maintainAspectRatio: false,
            plugins: {
                legend: { display: false },
                tooltip: {
                    callbacks: {
                        afterLabel: ctx => {
                            const d = data[ctx.dataIndex];
                            return `Orders: ${d.orders.toLocaleString()}\nCustomers: ${d.customers}`;
                        },
                        label: ctx => `Revenue: $${ctx.parsed.y.toLocaleString()}`
                    }
                }
            },
            scales: {
                x: { grid: { display: false } },
                y: {
                    grid: { color: 'rgba(99, 102, 241, 0.06)' },
                    ticks: { callback: v => '$' + (v / 1000000).toFixed(1) + 'M' }
                }
            }
        }
    });
}

// 5. Customer Segments (Radar)
function createSegmentsChart() {
    const ctx = document.getElementById('segmentsChart').getContext('2d');
    const data = DashboardData.customerSegments;
    const maxRev = Math.max(...data.map(d => d.revenue));
    const maxOrd = Math.max(...data.map(d => d.orders));
    const maxCust = Math.max(...data.map(d => d.customers));
    const maxAOV = Math.max(...data.map(d => d.aov));

    new Chart(ctx, {
        type: 'radar',
        data: {
            labels: ['Revenue', 'Orders', 'Customers', 'Avg Order Value'],
            datasets: data.map((d, i) => ({
                label: d.segment,
                data: [
                    (d.revenue / maxRev * 100).toFixed(1),
                    (d.orders / maxOrd * 100).toFixed(1),
                    (d.customers / maxCust * 100).toFixed(1),
                    (d.aov / maxAOV * 100).toFixed(1)
                ],
                backgroundColor: CHART_BG_COLORS[i],
                borderColor: CHART_COLORS[i],
                borderWidth: 2,
                pointBackgroundColor: CHART_COLORS[i],
                pointRadius: 4
            }))
        },
        options: {
            responsive: true,
            maintainAspectRatio: false,
            plugins: {
                legend: { position: 'bottom', labels: { font: { size: 11 } } }
            },
            scales: {
                r: {
                    angleLines: { color: 'rgba(99, 102, 241, 0.1)' },
                    grid: { color: 'rgba(99, 102, 241, 0.08)' },
                    pointLabels: { font: { size: 11 } },
                    ticks: { display: false },
                    suggestedMin: 0,
                    suggestedMax: 100
                }
            }
        }
    });
}

// 6. Payment Distribution
function createPaymentChart() {
    const ctx = document.getElementById('paymentChart').getContext('2d');
    const data = DashboardData.paymentDistribution;

    new Chart(ctx, {
        type: 'bar',
        data: {
            labels: data.map(d => d.method),
            datasets: [{
                label: 'Orders',
                data: data.map(d => d.orders),
                backgroundColor: CHART_COLORS.slice(0, data.length).map(c => c + '44'),
                borderColor: CHART_COLORS.slice(0, data.length),
                borderWidth: 1.5,
                borderRadius: 6,
                borderSkipped: false
            }]
        },
        options: {
            responsive: true,
            maintainAspectRatio: false,
            plugins: {
                legend: { display: false },
                tooltip: {
                    callbacks: {
                        afterLabel: ctx => {
                            const d = data[ctx.dataIndex];
                            return `Revenue: $${d.revenue.toLocaleString()}`;
                        }
                    }
                }
            },
            scales: {
                x: {
                    grid: { display: false },
                    ticks: { font: { size: 9 }, maxRotation: 45 }
                },
                y: {
                    grid: { color: 'rgba(99, 102, 241, 0.06)' }
                }
            }
        }
    });
}

// 7. Day of Week Orders
function createDayOfWeekChart() {
    const ctx = document.getElementById('dayOfWeekChart').getContext('2d');
    const data = DashboardData.dayOfWeekOrders;
    
    const gradient = ctx.createLinearGradient(0, 0, 0, 300);
    gradient.addColorStop(0, 'rgba(139, 92, 246, 0.4)');
    gradient.addColorStop(1, 'rgba(139, 92, 246, 0.05)');

    new Chart(ctx, {
        type: 'bar',
        data: {
            labels: data.map(d => d.day),
            datasets: [{
                label: 'Orders',
                data: data.map(d => d.orders),
                backgroundColor: gradient,
                borderColor: COLORS.violet.main,
                borderWidth: 1.5,
                borderRadius: 8,
                borderSkipped: false
            }]
        },
        options: {
            responsive: true,
            maintainAspectRatio: false,
            plugins: {
                legend: { display: false },
                tooltip: {
                    callbacks: {
                        afterLabel: ctx => {
                            const d = data[ctx.dataIndex];
                            return `Revenue: $${d.revenue.toLocaleString()}`;
                        }
                    }
                }
            },
            scales: {
                x: { grid: { display: false } },
                y: { grid: { color: 'rgba(99, 102, 241, 0.06)' } }
            }
        }
    });
}

// 8. Quarterly Performance (Bar + Line combo)
function createQuarterlyChart() {
    const ctx = document.getElementById('quarterlyChart').getContext('2d');
    const data = DashboardData.quarterlyPerformance;
    const labels = data.map(d => `${d.quarter} ${d.year}`);

    const barGrad = ctx.createLinearGradient(0, 0, 0, 320);
    barGrad.addColorStop(0, 'rgba(99, 102, 241, 0.35)');
    barGrad.addColorStop(1, 'rgba(99, 102, 241, 0.08)');

    new Chart(ctx, {
        type: 'bar',
        data: {
            labels,
            datasets: [
                {
                    label: 'Revenue',
                    data: data.map(d => d.revenue),
                    backgroundColor: barGrad,
                    borderColor: COLORS.indigo.main,
                    borderWidth: 1.5,
                    borderRadius: 8,
                    borderSkipped: false,
                    yAxisID: 'y'
                },
                {
                    label: 'QoQ Growth %',
                    data: data.map(d => d.growth),
                    type: 'line',
                    borderColor: COLORS.amber.main,
                    backgroundColor: 'transparent',
                    borderWidth: 2.5,
                    pointRadius: 5,
                    pointBackgroundColor: COLORS.amber.main,
                    pointBorderColor: '#0a0e1a',
                    pointBorderWidth: 2,
                    tension: 0.3,
                    yAxisID: 'y1'
                }
            ]
        },
        options: {
            responsive: true,
            maintainAspectRatio: false,
            interaction: { mode: 'index', intersect: false },
            plugins: {
                legend: { position: 'top', align: 'end' },
                tooltip: {
                    callbacks: {
                        label: ctx => {
                            if (ctx.dataset.label === 'Revenue') {
                                return `Revenue: $${ctx.parsed.y.toLocaleString()}`;
                            }
                            return ctx.parsed.y !== null ? `Growth: ${ctx.parsed.y}%` : 'Growth: N/A';
                        }
                    }
                }
            },
            scales: {
                x: { grid: { display: false } },
                y: {
                    position: 'left',
                    grid: { color: 'rgba(99, 102, 241, 0.06)' },
                    ticks: { callback: v => '$' + (v / 1000000).toFixed(1) + 'M' }
                },
                y1: {
                    position: 'right',
                    grid: { display: false },
                    ticks: { callback: v => v + '%' }
                }
            }
        }
    });
}

// ============================================================================
// Chart Toggle (Revenue vs Orders view)
// ============================================================================
function initChartToggle() {
    const buttons = document.querySelectorAll('.chart-btn[data-view]');
    buttons.forEach(btn => {
        btn.addEventListener('click', () => {
            buttons.forEach(b => b.classList.remove('active'));
            btn.classList.add('active');
            
            const view = btn.dataset.view;
            const data = DashboardData.monthlyRevenue;

            if (view === 'orders') {
                revenueTrendChart.data.datasets[0].data = data.map(d => d.orders);
                revenueTrendChart.data.datasets[0].label = 'Orders';
                revenueTrendChart.data.datasets[1].data = data.map(d => d.orders * 0.3);
                revenueTrendChart.data.datasets[1].label = 'Returning';
                revenueTrendChart.options.scales.y.ticks.callback = v => v.toLocaleString();
                revenueTrendChart.options.plugins.tooltip.callbacks.label = 
                    ctx => `${ctx.dataset.label}: ${ctx.parsed.y.toLocaleString()}`;
            } else {
                revenueTrendChart.data.datasets[0].data = data.map(d => d.revenue);
                revenueTrendChart.data.datasets[0].label = 'Revenue';
                revenueTrendChart.data.datasets[1].data = data.map(d => d.profit);
                revenueTrendChart.data.datasets[1].label = 'Profit';
                revenueTrendChart.options.scales.y.ticks.callback = v => '$' + (v / 1000).toFixed(0) + 'K';
                revenueTrendChart.options.plugins.tooltip.callbacks.label = 
                    ctx => `${ctx.dataset.label}: $${ctx.parsed.y.toLocaleString()}`;
            }
            revenueTrendChart.update();
        });
    });
}
