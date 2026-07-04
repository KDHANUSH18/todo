// Load menu items for admin panel
function loadMenuItemsList() {
    const menuItems = JSON.parse(localStorage.getItem('menuItems') || '[]');
    const itemsContainer = document.getElementById('menuItemsList');
    itemsContainer.innerHTML = '';

    if (menuItems.length === 0) {
        itemsContainer.innerHTML = '<p>No menu items. Add your first item using the form.</p>';
        return;
    }

    menuItems.forEach(item => {
        const itemCard = document.createElement('div');
        itemCard.className = 'admin-item-card';
        itemCard.innerHTML = `
            <img src="${item.image}" alt="${item.name}" onerror="this.src='https://via.placeholder.com/300x200?text=${encodeURIComponent(item.name)}'">
            <div class="admin-item-info">
                <h3>${item.name}</h3>
                <div class="price">₹${item.price.toFixed(2)}</div>
                ${item.category ? `<div class="category">Category: ${item.category}</div>` : ''}
            </div>
            <div class="admin-item-actions">
                <button class="btn-edit" onclick="editItem(${item.id})">Edit</button>
                <button class="btn-delete" onclick="deleteItem(${item.id})">Delete</button>
            </div>
        `;
        itemsContainer.appendChild(itemCard);
    });
}

// Handle form submit (Create/Update)
function handleFormSubmit(event) {
    event.preventDefault();
    
    const itemId = document.getElementById('itemId').value;
    const name = document.getElementById('itemName').value.trim();
    const price = parseFloat(document.getElementById('itemPrice').value);
    const image = document.getElementById('itemImage').value.trim();
    const category = document.getElementById('itemCategory').value.trim();

    if (!name || !price || !image) {
        alert('Please fill in all required fields');
        return;
    }

    let menuItems = JSON.parse(localStorage.getItem('menuItems') || '[]');

    if (itemId) {
        // Update existing item
        const index = menuItems.findIndex(item => item.id === parseInt(itemId));
        if (index !== -1) {
            menuItems[index] = {
                id: parseInt(itemId),
                name,
                price,
                image,
                category: category || 'Uncategorized'
            };
            showNotification('Menu item updated successfully!');
        }
    } else {
        // Create new item
        const newId = menuItems.length > 0 
            ? Math.max(...menuItems.map(item => item.id)) + 1 
            : 1;
        
        menuItems.push({
            id: newId,
            name,
            price,
            image,
            category: category || 'Uncategorized'
        });
        showNotification('Menu item added successfully!');
    }

    localStorage.setItem('menuItems', JSON.stringify(menuItems));
    loadMenuItemsList();
    resetForm();
}

// Edit item
function editItem(itemId) {
    const menuItems = JSON.parse(localStorage.getItem('menuItems') || '[]');
    const item = menuItems.find(i => i.id === itemId);

    if (!item) {
        alert('Item not found');
        return;
    }

    document.getElementById('itemId').value = item.id;
    document.getElementById('itemName').value = item.name;
    document.getElementById('itemPrice').value = item.price;
    document.getElementById('itemImage').value = item.image;
    document.getElementById('itemCategory').value = item.category || '';
    document.getElementById('formTitle').textContent = 'Edit Menu Item';

    // Scroll to form
    document.querySelector('.admin-form').scrollIntoView({ behavior: 'smooth' });
}

// Delete item
function deleteItem(itemId) {
    if (!confirm('Are you sure you want to delete this menu item?')) {
        return;
    }

    let menuItems = JSON.parse(localStorage.getItem('menuItems') || '[]');
    menuItems = menuItems.filter(item => item.id !== itemId);
    localStorage.setItem('menuItems', JSON.stringify(menuItems));
    
    loadMenuItemsList();
    showNotification('Menu item deleted successfully!');
}

// Reset form
function resetForm() {
    document.getElementById('menuForm').reset();
    document.getElementById('itemId').value = '';
    document.getElementById('formTitle').textContent = 'Add New Menu Item';
}

// Notification function
function showNotification(message) {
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

// Initialize on page load
document.addEventListener('DOMContentLoaded', function() {
    loadMenuItemsList();
});


