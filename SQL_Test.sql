SELECT TOP 20 
		SalesOrderID
		, OrderDate AS [تاریخ سفارش]
		, CustomerID 
		, TotalDue AS [مبلغ نهای سفارش]
		, SalesPersonID
FROM Sales.SalesOrderHeader

SELECT TOP 20 
		SalesOrderID
		, OrderQty AS [ تعداد هر سفارش]
		, UnitPrice
		,LineTotal
		
FROM Sales.SalesOrderDetail