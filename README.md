# School Fundraising Services

A fundraising platform with campaign planning, product sales tracking, donation collection, and comprehensive reporting for school fundraising companies.

The contract tracks campaigns from creation through completion, automatically calculating raised amounts from both product sales and direct donations. Each campaign has a goal, date range, and status that prevents new transactions after closing.

Product sales calculate totals automatically (price × quantity) and update campaign raised amounts. Donations support anonymous giving for privacy-conscious donors. Both sales and donations validate that campaigns are active before accepting contributions.

Platform-wide metrics track total campaigns created and cumulative funds raised across all schools. The raised-amount field in each campaign updates atomically with every transaction, ensuring accurate real-time reporting.
