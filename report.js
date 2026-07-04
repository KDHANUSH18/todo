// Generate monthly sales report
function generateMonthlyReport() {
    const transactions = JSON.parse(localStorage.getItem('transactions') || '[]');
    const reportContent = document.getElementById('reportContent');
    
    if (transactions.length === 0) {
        reportContent.innerHTML = '<p>No transactions found for this month.</p>';
        return;
    }

    // Get current month transactions
    const now = new Date();
    const currentMonth = now.getMonth();
    const currentYear = now.getFullYear();

    const monthlyTransactions = transactions.filter(transaction => {
        const transactionDate = new Date(transaction.date);
        return transactionDate.getMonth() === currentMonth && 
               transactionDate.getFullYear() === currentYear;
    });

    if (monthlyTransactions.length === 0) {
        reportContent.innerHTML = '<p>No transactions found for this month.</p>';
        return;
    }

    // Calculate totals
    const totalSales = monthlyTransactions.reduce((sum, t) => sum + t.total, 0);
    const totalTransactions = monthlyTransactions.length;
    const averageTransaction = totalSales / totalTransactions;

    // Group by date
    const dailySales = {};
    monthlyTransactions.forEach(transaction => {
        const date = new Date(transaction.date).toLocaleDateString();
        if (!dailySales[date]) {
            dailySales[date] = { count: 0, total: 0 };
        }
        dailySales[date].count += 1;
        dailySales[date].total += transaction.total;
    });

    // Item-wise sales
    const itemSales = {};
    monthlyTransactions.forEach(transaction => {
        transaction.items.forEach(item => {
            if (!itemSales[item.name]) {
                itemSales[item.name] = { quantity: 0, revenue: 0 };
            }
            itemSales[item.name].quantity += item.quantity;
            itemSales[item.name].revenue += item.price * item.quantity;
        });
    });

    // Generate report HTML
    let reportHTML = `
        <div class="report-section">
            <h3>Summary</h3>
            <div class="report-stat">
                <span class="report-stat-label">Total Sales:</span>
                <span class="report-stat-value">₹${totalSales.toFixed(2)}</span>
            </div>
            <div class="report-stat">
                <span class="report-stat-label">Total Transactions:</span>
                <span class="report-stat-value">${totalTransactions}</span>
            </div>
            <div class="report-stat">
                <span class="report-stat-label">Average Transaction:</span>
                <span class="report-stat-value">₹${averageTransaction.toFixed(2)}</span>
            </div>
        </div>

        <div class="report-section">
            <h3>Daily Sales Breakdown</h3>
            <table class="report-table">
                <thead>
                    <tr>
                        <th>Date</th>
                        <th>Transactions</th>
                        <th>Total Sales</th>
                    </tr>
                </thead>
                <tbody>
    `;

    // Sort dates
    const sortedDates = Object.keys(dailySales).sort((a, b) => {
        return new Date(a) - new Date(b);
    });

    sortedDates.forEach(date => {
        reportHTML += `
            <tr>
                <td>${date}</td>
                <td>${dailySales[date].count}</td>
                <td>₹${dailySales[date].total.toFixed(2)}</td>
            </tr>
        `;
    });

    reportHTML += `
                </tbody>
            </table>
        </div>

        <div class="report-section">
            <h3>Item-wise Sales</h3>
            <table class="report-table">
                <thead>
                    <tr>
                        <th>Item Name</th>
                        <th>Quantity Sold</th>
                        <th>Revenue</th>
                    </tr>
                </thead>
                <tbody>
    `;

    // Sort items by revenue
    const sortedItems = Object.entries(itemSales).sort((a, b) => b[1].revenue - a[1].revenue);

    sortedItems.forEach(([itemName, data]) => {
        reportHTML += `
            <tr>
                <td>${itemName}</td>
                <td>${data.quantity}</td>
                <td>₹${data.revenue.toFixed(2)}</td>
            </tr>
        `;
    });

    reportHTML += `
                </tbody>
            </table>
        </div>
    `;

    reportContent.innerHTML = reportHTML;
}


