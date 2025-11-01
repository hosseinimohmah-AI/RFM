WITH RFM_Data AS (
    SELECT 
        CustomerID,
        DATEDIFF(DAY, MAX(OrderDate), GETDATE()) AS Recency,
        COUNT(DISTINCT h.SalesOrderID) AS Frequency,
        SUM(LineTotal) AS Monetary
    FROM Sales.SalesOrderHeader AS h 
    INNER JOIN Sales.SalesOrderDetail AS d ON h.SalesOrderID = d.SalesOrderID
    GROUP BY CustomerID
),

-----------------------------------------------------------------------------

RFM_Score AS (
		SELECT 
				CustomerID
				,Recency
				,Frequency
				,Monetary
				,NTILE(5) OVER (ORDER BY Recency DESC) AS R_Score
				,NTILE(5) OVER (ORDER BY Frequency)	   AS F_Score
				,NTILE(5) OVER (ORDER BY Monetary)     AS M_Score

		FROM RFM_Data 
),

---------------------------------------------------------------------------

RFM_Combined AS (
			SELECT 
					CustomerID
					,R_Score
					,F_Score
					,M_Score
					,CONCAT(R_Score ,F_Score ,M_Score ) AS RFM_Score
					,(R_Score + F_Score + M_Score) AS RFM_Total

			FROM RFM_Score
)

---------------------------------------------------------------------------

SELECT 
    CustomerID,
    RFM_Score,
    RFM_Total,
    CASE 
        WHEN RFM_Score IN ('555','554','545','544','455','454','445','444') THEN N'قهرمانان (Champions)'
        WHEN RFM_Score LIKE '[4-5][4-5]5' THEN N'خوش‌حساب‌های وفادار (Loyal Big Spenders)'
        WHEN RFM_Score LIKE '[4-5]5[1-4]' THEN N'مشتریان وفادار (Loyal Customers)'
        WHEN RFM_Score LIKE '5[1-4][1-4]' THEN N'مشتریان جدید (New Customers)'
        WHEN RFM_Score LIKE '[3-4][3-4][3-4]' THEN N'مشتریان معمولی (Regulars)'
        WHEN RFM_Score LIKE '[2-3]5[1-5]' THEN N'مشتریان در معرض خطر (At Risk)'
        WHEN RFM_Score LIKE '[1-2][4-5][1-5]' THEN N'مشتریان در حال از دست رفتن (Slipping Away)'
        WHEN RFM_Score LIKE '[1-2][1-3][4-5]' THEN N'مشتریان قیمت‌محور (Price Sensitive)'
        WHEN RFM_Score LIKE '[1-2][1-3][1-3]' THEN N'مشتریان خوابیده (Hibernating)'
        WHEN RFM_Score LIKE '1[1-5][1-5]' THEN N'مشتریان از دست رفته (Lost)'
        ELSE N'سایر مشتریان (Others)'
    END AS Customer_Segment,
    CASE 
        WHEN R_Score >= 4 THEN N'تازه (Recent)'
        WHEN R_Score = 3 THEN N'متوسط (Neutral)'
        ELSE N'کهنه (Dormant)'
    END AS Recency_Status,
    CASE 
        WHEN F_Score >= 4 THEN N'پرتکرار (Frequent)'
        WHEN F_Score = 3 THEN N'متوسط (Occasional)'
        ELSE N'کم‌تکرار (Infrequent)'
    END AS Frequency_Status,
    CASE 
        WHEN M_Score >= 4 THEN N'پولساز (High Value)'
        WHEN M_Score = 3 THEN N'متوسط (Medium Value)'
        ELSE N'کم‌ارزش (Low Value)'
    END AS Monetary_Status
FROM rfm_combined
ORDER BY RFM_Total DESC;