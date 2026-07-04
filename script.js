// Initialize menu items if not exists
function initializeMenuItems() {
    if (!localStorage.getItem('menuItems')) {
        const defaultItems = [
            { id: 1, name: 'Idly', price: 25.00, image: 'https://images.unsplash.com/photo-1588168333986-5078d3ae3976?w=400&h=300&fit=crop', category: 'Breakfast' },
            { id: 2, name: 'Coffee', price: 20.00, image: 'https://images.unsplash.com/photo-1517487881594-2787fef5ebf7?w=400&h=300&fit=crop', category: 'Beverage' },
            { id: 3, name: 'Puri', price: 30.00, image: 'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?w=400&h=300&fit=crop', category: 'Breakfast' },
            { id: 4, name: 'Dosai', price: 35.00, image: 'https://images.unsplash.com/photo-1596797038530-2c107229654b?w=400&h=300&fit=crop', category: 'Breakfast' },
            { id: 5, name: 'Tea', price: 15.00, image: 'https://images.unsplash.com/photo-1556679343-c7306c1976bc?w=400&h=300&fit=crop', category: 'Beverage' },
            { id: 6, name: 'Puttu', price: 40.00, image: 'https://images.unsplash.com/photo-1567620905732-2d1ec7ab7445?w=400&h=300&fit=crop', category: 'Breakfast' },
            { id: 7, name: 'Poori', price: 30.00, image: 'https://images.unsplash.com/photo-1565299624946-b28f40a0ae38?w=400&h=300&fit=crop', category: 'Breakfast' }
        ];
        localStorage.setItem('menuItems', JSON.stringify(defaultItems));
    }
    if (!localStorage.getItem('transactions')) {
        localStorage.setItem('transactions', JSON.stringify([]));
    }
}

// Load menu items
function loadMenuItems() {
    const menuItems = JSON.parse(localStorage.getItem('menuItems') || '[]');
    const menuContainer = document.getElementById('menuItems');
    menuContainer.innerHTML = '';

    if (menuItems.length === 0) {
        menuContainer.innerHTML = '<p>No menu items available. Please add items from Admin Panel.</p>';
        return;
    }

    menuItems.forEach(item => {
        const menuItemDiv = document.createElement('div');
        menuItemDiv.className = 'menu-item';
        menuItemDiv.onclick = () => addToCart(item.id);
        menuItemDiv.innerHTML = `
            <img src="${item.image}" alt="${item.name}" onerror="this.src='https://images.unsplash.com/photo-1546069901-ba9599a7e63c?w=400&h=300&fit=crop'">
            <div class="menu-item-info">
                <h3>${item.name}</h3>
                <div class="price">₹${item.price.toFixed(2)}</div>
            </div>
        `;
        menuContainer.appendChild(menuItemDiv);
    });
}

// Cart management
function getCart() {
    return JSON.parse(localStorage.getItem('cart') || '[]');
}

function saveCart(cart) {
    localStorage.setItem('cart', JSON.stringify(cart));
}

function addToCart(itemId) {
    const menuItems = JSON.parse(localStorage.getItem('menuItems') || '[]');
    const item = menuItems.find(i => i.id === itemId);
    
    if (!item) return;

    let cart = getCart();
    const existingItem = cart.find(c => c.id === itemId);

    if (existingItem) {
        existingItem.quantity += 1;
    } else {
        cart.push({
            id: item.id,
            name: item.name,
            price: item.price,
            quantity: 1
        });
    }

    saveCart(cart);
    updateCart();
    showNotification(`${item.name} added to cart!`);
}

function removeFromCart(itemId) {
    let cart = getCart();
    cart = cart.filter(item => item.id !== itemId);
    saveCart(cart);
    updateCart();
}

function updateQuantity(itemId, change) {
    let cart = getCart();
    const item = cart.find(c => c.id === itemId);
    
    if (item) {
        item.quantity += change;
        if (item.quantity <= 0) {
            removeFromCart(itemId);
        } else {
            saveCart(cart);
            updateCart();
        }
    }
}

function updateCart() {
    const cart = getCart();
    const cartContainer = document.getElementById('cartItems');
    
    if (cart.length === 0) {
        cartContainer.innerHTML = '<p class="empty-cart">Your cart is empty</p>';
        calculateTotal();
        return;
    }

    cartContainer.innerHTML = '';
    cart.forEach(item => {
        const cartItemDiv = document.createElement('div');
        cartItemDiv.className = 'cart-item';
        cartItemDiv.innerHTML = `
            <div class="cart-item-info">
                <h4>${item.name}</h4>
                <div class="item-price">₹${item.price.toFixed(2)} each</div>
            </div>
            <div class="cart-item-controls">
                <div class="quantity-controls">
                    <button class="quantity-btn" onclick="updateQuantity(${item.id}, -1)">-</button>
                    <span class="quantity">${item.quantity}</span>
                    <button class="quantity-btn" onclick="updateQuantity(${item.id}, 1)">+</button>
                </div>
                <button class="remove-btn" onclick="removeFromCart(${item.id})">Remove</button>
            </div>
        `;
        cartContainer.appendChild(cartItemDiv);
    });

    calculateTotal();
}

function calculateTotal() {
    const cart = getCart();
    const total = cart.reduce((sum, item) => sum + (item.price * item.quantity), 0);

    document.getElementById('total').textContent = `₹${total.toFixed(2)}`;
}

function clearCart() {
    if (confirm('Are you sure you want to clear the cart?')) {
        saveCart([]);
        updateCart();
        showNotification('Cart cleared!');
    }
}

// Payment modal
function showPaymentModal() {
    const cart = getCart();
    if (cart.length === 0) {
        alert('Your cart is empty!');
        return;
    }

    const total = calculateTotalAmount();
    document.getElementById('paymentAmount').textContent = total.toFixed(2);
    
    const modal = document.getElementById('paymentModal');
    modal.style.display = 'block';

    // Generate QR code
    const qrContainer = document.getElementById('qrcode');
    qrContainer.innerHTML = '';
    
    const upiString = `upi://pay?pa=restaurant@paytm&pn=Restaurant&am=${total.toFixed(2)}&cu=INR&tn=Restaurant%20Bill`;
    
    // Create canvas element for QR code
    const canvas = document.createElement('canvas');
    qrContainer.appendChild(canvas);
    
    QRCode.toCanvas(canvas, upiString, {
        width: 250,
        margin: 2,
        color: {
            dark: '#000000',
            light: '#FFFFFF'
        }
    }, function (error) {
        if (error) {
            console.error('QR Code generation error:', error);
            qrContainer.innerHTML = '<p>QR Code generation failed. Please try again.</p>';
        }
    });
}

function closePaymentModal() {
    document.getElementById('paymentModal').style.display = 'none';
}

function calculateTotalAmount() {
    const cart = getCart();
    return cart.reduce((sum, item) => sum + (item.price * item.quantity), 0);
}

function completePayment() {
    const cart = getCart();
    if (cart.length === 0) {
        alert('Cart is empty!');
        return;
    }

    const total = calculateTotalAmount();
    const transaction = {
        id: Date.now(),
        date: new Date().toISOString(),
        items: [...cart],
        total: total
    };

    // Save transaction
    const transactions = JSON.parse(localStorage.getItem('transactions') || '[]');
    transactions.push(transaction);
    localStorage.setItem('transactions', JSON.stringify(transactions));

    // Clear cart
    saveCart([]);
    updateCart();
    closePaymentModal();
    
    showNotification('Payment completed successfully!');
}

// Bill printing
function printBill() {
    const cart = getCart();
    if (cart.length === 0) {
        alert('Your cart is empty!');
        return;
    }

    const total = cart.reduce((sum, item) => sum + (item.price * item.quantity), 0);

    const printWindow = window.open('', '_blank');
    printWindow.document.write(`
        <!DOCTYPE html>
        <html>
        <head>
            <title>Bill</title>
            <style>
                body {
                    font-family: Arial, sans-serif;
                    padding: 40px;
                    max-width: 600px;
                    margin: 0 auto;
                }
                .bill-header {
                    text-align: center;
                    border-bottom: 3px solid #333;
                    padding-bottom: 20px;
                    margin-bottom: 30px;
                }
                .bill-header h1 {
                    margin: 0;
                    color: #333;
                }
                .bill-info {
                    margin-bottom: 20px;
                    color: #666;
                }
                .bill-items {
                    margin: 30px 0;
                }
                .bill-item {
                    display: flex;
                    justify-content: space-between;
                    padding: 10px 0;
                    border-bottom: 1px solid #e0e0e0;
                }
                .bill-item-name {
                    flex: 1;
                }
                .bill-item-qty {
                    margin: 0 20px;
                }
                .bill-item-price {
                    font-weight: bold;
                }
                .bill-summary {
                    margin-top: 30px;
                    padding-top: 20px;
                    border-top: 2px solid #333;
                }
                .bill-row {
                    display: flex;
                    justify-content: space-between;
                    margin-bottom: 10px;
                }
                .bill-total {
                    font-size: 1.5rem;
                    font-weight: bold;
                    color: #f5576c;
                    margin-top: 10px;
                }
                .bill-footer {
                    text-align: center;
                    margin-top: 40px;
                    padding-top: 20px;
                    border-top: 1px solid #e0e0e0;
                    color: #666;
                }
            </style>
        </head>
        <body>
            <div class="bill-header">
                <h1>Restaurant Bill</h1>
            </div>
            <div class="bill-info">
                <p><strong>Date:</strong> ${new Date().toLocaleString()}</p>
            </div>
            <div class="bill-items">
                ${cart.map(item => `
                    <div class="bill-item">
                        <span class="bill-item-name">${item.name}</span>
                        <span class="bill-item-qty">${item.quantity} x ₹${item.price.toFixed(2)}</span>
                        <span class="bill-item-price">₹${(item.price * item.quantity).toFixed(2)}</span>
                    </div>
                `).join('')}
            </div>
            <div class="bill-summary">
                <div class="bill-row bill-total">
                    <span>Total:</span>
                    <span>₹${total.toFixed(2)}</span>
                </div>
            </div>
            <div class="bill-footer">
                <p>Thank you for your visit!</p>
            </div>
        </body>
        </html>
    `);
    printWindow.document.close();
    printWindow.print();
}

// Navigation functions
function showMainMenu() {
    window.location.href = 'index.html';
}

function showMonthlyReport() {
    if (typeof generateMonthlyReport === 'function') {
        generateMonthlyReport();
        document.getElementById('reportModal').style.display = 'block';
    }
}

function closeReportModal() {
    document.getElementById('reportModal').style.display = 'none';
}

function printReport() {
    const reportContent = document.getElementById('reportContent').innerHTML;
    const printWindow = window.open('', '_blank');
    printWindow.document.write(`
        <!DOCTYPE html>
        <html>
        <head>
            <title>Monthly Sales Report</title>
            <style>
                body {
                    font-family: Arial, sans-serif;
                    padding: 40px;
                }
                h1 {
                    text-align: center;
                    color: #333;
                }
            </style>
        </head>
        <body>
            <h1>Monthly Sales Report</h1>
            ${reportContent}
        </body>
        </html>
    `);
    printWindow.document.close();
    printWindow.print();
}

// Notification function
function showNotification(message) {
    // Simple notification (can be enhanced with a toast library)
    const notification = document.createElement('div');
    notification.style.cssText = `
        position: fixed;
        top: 20px;
        right: 20px;
        background: #28a745;
        color: white;
        padding: 15px 25px;
        border-radius: 8px;
        box-shadow: 0 5px 15px rgba(0,0,0,0.3);
        z-index: 10000;
        animation: slideIn 0.3s;
    `;
    notification.textContent = message;
    document.body.appendChild(notification);
    
    setTimeout(() => {
        notification.style.animation = 'slideOut 0.3s';
        setTimeout(() => notification.remove(), 300);
    }, 2000);
}

// Close modal when clicking outside
window.onclick = function(event) {
    const paymentModal = document.getElementById('paymentModal');
    const reportModal = document.getElementById('reportModal');
    
    if (event.target === paymentModal) {
        closePaymentModal();
    }
    if (event.target === reportModal) {
        closeReportModal();
    }
}

// Initialize on page load
document.addEventListener('DOMContentLoaded', function() {
    initializeMenuItems();
    loadMenuItems();
    updateCart();
});

