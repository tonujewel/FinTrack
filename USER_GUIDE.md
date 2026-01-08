# FinTrack User Guide 📖

Welcome to FinTrack! This guide will help you get the most out of your personal finance management app.

## Table of Contents

- [Getting Started](#getting-started)
- [Account Management](#account-management)
- [Expense Tracking](#expense-tracking)
- [Budget Management](#budget-management)
- [Loan Management](#loan-management)
- [Project Management](#project-management)
- [Categories](#categories)
- [Contacts & Clients](#contacts--clients)
- [Dashboard](#dashboard)
- [Reports](#reports)
- [Notifications](#notifications)
- [Tips & Best Practices](#tips--best-practices)

## Getting Started

### First Time Setup

When you first open FinTrack, follow these steps:

1. **Create Your First Account**
   - Tap the "Accounts" card on the dashboard
   - Tap the "+" button
   - Choose account type (Cash, Bank, Credit Card, or Mobile Wallet)
   - Enter account details
   - Set initial balance

2. **Set Up Categories**
   - Tap "Categories" on the dashboard
   - Tap "+" to create categories
   - Create both expense and income categories
   - Example: Food, Transport, Salary, etc.

3. **Create Your First Budget** (Optional)
   - Tap "Budgets" on the dashboard
   - Tap "+" to create a budget
   - Select a category
   - Set budget limit and period

4. **Start Tracking Expenses**
   - Use "Add Expense" quick action on dashboard
   - Or navigate to Expenses and tap "+"

## Account Management

### Account Types

FinTrack supports four types of accounts:

1. **Cash** 💵
   - Physical cash you carry
   - No additional fields required

2. **Bank Account** 🏦
   - Checking or savings accounts
   - Track bank balances

3. **Credit Card** 💳
   - Credit card accounts
   - Additional fields:
     - Card number (last 4 digits)
     - Credit limit
     - Billing date
     - Due date

4. **Mobile Wallet** 📱
   - Digital wallets (PayPal, Venmo, etc.)
   - Track digital money

### Creating an Account

1. Navigate to **Accounts**
2. Tap the **+** button
3. Fill in the details:
   - **Account Name**: e.g., "Main Checking"
   - **Account Type**: Select from dropdown
   - **Currency**: Default is USD
   - **Initial Balance**: Starting balance
   - **Note**: Optional description
4. For credit cards, fill additional fields
5. Tap **Create Account**

### Transferring Money

Transfer money between accounts:

1. Navigate to **Accounts**
2. Tap **Transfer** button (or use dashboard quick action)
3. Select **From Account**
4. Select **To Account**
5. Enter **Amount**
6. Add **Note** (optional)
7. Select **Date**
8. Tap **Transfer**

**Note**: Transfers are atomic - both accounts update simultaneously.

### Viewing Account Balance

- **Dashboard**: See total balance across all accounts
- **Account List**: See individual account balances
- **Balance Calculation**: Real-time, based on all transactions

## Expense Tracking

### Recording an Expense

1. **Quick Method** (from Dashboard):
   - Tap "Add Expense" quick action
   - Fill in details
   - Tap "Add Expense"

2. **Full Method**:
   - Navigate to **Expenses**
   - Tap **+** button
   - Fill in:
     - **Amount**: How much you spent
     - **Category**: What type of expense
     - **Account**: Which account you paid from
     - **Date**: When you spent it
     - **Recurring**: Check if it repeats
     - **Note**: Optional description
   - Tap **Add Expense**

### Viewing Expenses

Expenses are grouped by date:
- **Today**: Current day expenses
- **Yesterday**: Previous day
- **Older**: Formatted as "MMM DD, YYYY"

Each group shows:
- Total spent that day
- Individual expense details
- Category and account names

### Recurring Expenses

Mark expenses as recurring for:
- Subscriptions (Netflix, Spotify, etc.)
- Regular bills (rent, utilities, etc.)
- Periodic payments

**Note**: Currently manual - you need to record each occurrence.

## Budget Management

### Creating a Budget

1. Navigate to **Budgets**
2. Tap **+** button
3. Fill in:
   - **Category**: Select expense category
   - **Budget Limit**: Maximum amount to spend
   - **Period**: Monthly or Yearly
   - **Rollover**: Enable to carry unused budget forward
4. Tap **Create Budget**

**Important**: One budget per category.

### Understanding Budget Status

Budgets show color-coded progress:

- **Green** (< 75%): On track ✅
- **Yellow** (75-90%): Warning ⚠️
- **Orange** (90-100%): Caution 🟠
- **Red** (> 100%): Exceeded 🔴

### Budget Information Displayed

- **Spent**: Amount used so far
- **Remaining**: Amount left (or over if exceeded)
- **Percentage**: Usage percentage
- **Budget Limit**: Total budget amount
- **Period**: Monthly or Yearly

### Rollover Feature

When enabled:
- Unused budget carries to next period
- Example: $100 budget, spent $80
- Next period starts with $120 ($100 + $20 unused)

## Loan Management

### Types of Loans

1. **Loans Given** 💰
   - Money you lent to others
   - Track who owes you

2. **Loans Taken** 💸
   - Money you borrowed
   - Track what you owe

### Creating a Loan

1. Navigate to **Loans**
2. Tap **+** button
3. Fill in:
   - **Contact**: Who the loan is with
   - **Loan Type**: Given or Taken
   - **Principal Amount**: Original loan amount
   - **Interest Rate**: Annual interest rate (%)
   - **Start Date**: When loan started
   - **Due Date**: When it's due (optional)
   - **Note**: Optional description
4. Tap **Create Loan**

### Recording Repayment

1. Navigate to **Loans**
2. Tap on a loan
3. Tap **Add Repayment**
4. Fill in:
   - **Account**: Which account receives/pays
   - **Amount**: Repayment amount
   - **Date**: When payment was made
   - **Note**: Optional
5. Tap **Add Repayment**

**Features**:
- Overpayment prevention
- Automatic loan closure when fully paid
- Balance tracking

### Recording Interest Payment

1. Tap on a loan
2. Tap **Add Interest**
3. Fill in details
4. Tap **Add Interest Payment**

### Loan Status

- **Active**: Loan has remaining balance
- **Closed**: Loan fully paid

## Project Management

### Creating a Project

1. Navigate to **Projects**
2. Tap **+** button
3. Fill in:
   - **Project Name**: e.g., "Website Development"
   - **Client**: Select client (optional)
   - **Start Date**: When project started
   - **End Date**: Expected completion (optional)
   - **Note**: Project description
4. Tap **Create Project**

### Recording Project Payment

1. Tap on a project
2. Tap **Add Payment**
3. Fill in:
   - **Amount**: Payment received
   - **Date**: When received
   - **Note**: Optional
4. Tap **Add Payment**

### Recording Project Expense

1. Tap on a project
2. Tap **Add Expense**
3. Fill in expense details
4. Tap **Add Expense**

### Viewing Project Profit

Project card shows:
- **Total Payments**: Money received
- **Total Expenses**: Money spent
- **Profit**: Payments - Expenses

## Categories

### Category Types

1. **Expense**: For tracking spending
2. **Income**: For tracking earnings
3. **Both**: Can be used for either

### Creating Categories

1. Navigate to **Categories**
2. Tap **+** button
3. Fill in:
   - **Category Name**: e.g., "Food"
   - **Type**: Expense, Income, or Both
   - **Parent Category**: Optional (for subcategories)
   - **Color**: Choose a color
4. Tap **Create Category**

### Hierarchical Categories

Create subcategories for better organization:

**Example**:
- Food (parent)
  - Groceries (child)
  - Restaurants (child)
  - Fast Food (child)

**Rules**:
- Subcategories must match parent type
- Parent type "Both" accepts any child type
- Cannot delete categories with subcategories

## Contacts & Clients

### Contacts (for Loans)

1. Navigate to **Contacts**
2. Tap **+** button
3. Fill in:
   - **Name**: Contact name
   - **Type**: Person or Organization
   - **Phone**: Optional
   - **Email**: Optional
   - **Note**: Optional
4. Tap **Create Contact**

### Clients (for Projects)

1. Navigate to **Clients**
2. Tap **+** button
3. Fill in client details
4. Tap **Create Client**

## Dashboard

The dashboard provides an overview of your finances:

### Summary Cards

1. **Total Balance**
   - Sum of all account balances
   - Number of accounts
   - Tap to view accounts

2. **This Month's Expenses**
   - Total spent this month
   - Number of transactions
   - Tap to view expenses

3. **Budget Status**
   - Over-budget count / Total budgets
   - Color-coded status
   - Tap to view budgets

4. **Money Lent**
   - Total outstanding loans given
   - Number of active loans
   - Tap to view loans

5. **Money Owed**
   - Total outstanding loans taken
   - Number of active loans
   - Tap to view loans

### Quick Actions

Fast access to common tasks:
- **Add Expense**: Record new expense
- **Transfer**: Move money between accounts
- **New Budget**: Create budget
- **New Project**: Start project

### Feature Navigation

Access all features:
- Accounts
- Categories
- Contacts
- Projects

### Pull to Refresh

Swipe down on dashboard to refresh all data.

## Reports

View comprehensive analytics:

### Expense Summary

- **This Month**: Current month total
- **Last Month**: Previous month total
- **Change**: Percentage increase/decrease
- **Total Transactions**: All-time count

### Budget Performance

- **Total Budgets**: Number of budgets
- **On Track**: Budgets under limit
- **Over Budget**: Budgets exceeded
- **Total Spent**: Sum across all budgets
- **Total Limit**: Sum of all budget limits

### Account Summary

- **Total Accounts**: Number of accounts
- **Total Balance**: Sum of all balances
- **Positive Balance**: Accounts with money
- **Negative Balance**: Accounts in debt

## Notifications

Stay informed about important events:

### Budget Alerts

1. **Budget Exceeded** 🔴
   - Triggered when spending exceeds budget
   - Immediate notification

2. **Budget Warning** 🟠
   - Triggered at 90% budget usage
   - Helps prevent overspending

### Loan Reminders

1. **Loan Due Soon** 🟡
   - 7 days before due date
   - Daily reminder

2. **Loan Overdue** 🔴
   - After due date passes
   - Shows days overdue

## Tips & Best Practices

### Getting Started

1. **Start Simple**
   - Create 1-2 accounts
   - Add 5-10 categories
   - Set 2-3 budgets

2. **Be Consistent**
   - Record expenses daily
   - Review weekly
   - Adjust budgets monthly

3. **Use Categories Wisely**
   - Don't create too many
   - Use hierarchies for detail
   - Keep it simple

### Expense Tracking

1. **Record Immediately**
   - Track expenses as they happen
   - Use quick action on dashboard
   - Add notes for context

2. **Review Regularly**
   - Check expenses weekly
   - Look for patterns
   - Identify savings opportunities

3. **Use Recurring Flag**
   - Mark subscriptions
   - Track regular bills
   - Easy to spot in list

### Budget Management

1. **Start Conservative**
   - Set realistic budgets
   - Adjust based on actual spending
   - Use 3-month average

2. **Monitor Progress**
   - Check dashboard daily
   - Review budget list weekly
   - Adjust as needed

3. **Use Rollover Wisely**
   - Good for variable expenses
   - Not ideal for fixed budgets
   - Prevents "use it or lose it"

### Account Management

1. **Keep It Organized**
   - One account per real account
   - Use clear names
   - Update balances regularly

2. **Use Transfers**
   - Don't record as expenses
   - Keeps balances accurate
   - Maintains transaction history

3. **Regular Reconciliation**
   - Compare with bank statements
   - Verify balances monthly
   - Correct discrepancies

### Loan Tracking

1. **Set Due Dates**
   - Get reminders
   - Avoid late payments
   - Track obligations

2. **Record All Payments**
   - Track every repayment
   - Include interest separately
   - Maintain accurate balance

3. **Use Contacts**
   - Link loans to contacts
   - Keep contact info updated
   - Easy reference

## Keyboard Shortcuts (Desktop)

- **Ctrl/Cmd + N**: New expense (when in expenses)
- **Ctrl/Cmd + T**: Transfer (when in accounts)
- **Ctrl/Cmd + R**: Refresh
- **Ctrl/Cmd + F**: Search (when available)

## Data Management

### Backup

Currently, data is stored locally. To backup:
1. Export database file (future feature)
2. Or use device backup (iCloud, Google Drive)

### Data Privacy

- All data stored locally on device
- No cloud sync (currently)
- No data collection
- Complete privacy

## Troubleshooting

### Common Issues

**Q: Balance doesn't match bank statement**
- A: Verify all transactions recorded
- Check for missing transfers
- Reconcile with statement

**Q: Budget shows incorrect amount**
- A: Verify expense categories
- Check date range
- Refresh data

**Q: Can't delete category**
- A: Remove subcategories first
- Or delete expenses using it
- Then try again

**Q: Loan won't close**
- A: Verify all repayments recorded
- Check for rounding errors
- Balance must be exactly 0

## Getting Help

Need assistance?

1. **Check this guide**: Most questions answered here
2. **Review documentation**: See other .md files
3. **Report issues**: GitHub issues page
4. **Contact support**: support@example.com

---

**Happy tracking! 💰📊**
