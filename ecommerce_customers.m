// E-commerce Customer Insights: Power Query (M) script for FACT_Customers
// Source: Kaggle "E-commerce Customer Behavior Dataset" (ecommerce_customer_churn_dataset.csv)
//
// Before use, create a Text parameter named FilePath in Power Query
// (Home > Manage Parameters > New Parameter) and set it to the full path of your CSV file,
// e.g. C:\data\ecommerce_customer_churn_dataset.csv
//
// Missing or invalid values are labelled "Unknown" in every segment (never converted to 0).
let
    Source = Csv.Document(File.Contents(FilePath),[Delimiter=",", Columns=25, Encoding=65001, QuoteStyle=QuoteStyle.None]),
    #"Change Type" = Table.TransformColumnTypes(Source,{{"Column1", type text}, {"Column2", type text}, {"Column3", type text}, {"Column4", type text}, {"Column5", type text}, {"Column6", type text}, {"Column7", type text}, {"Column8", type text}, {"Column9", type text}, {"Column10", type text}, {"Column11", type text}, {"Column12", type text}, {"Column13", type text}, {"Column14", type text}, {"Column15", type text}, {"Column16", type text}, {"Column17", type text}, {"Column18", type text}, {"Column19", type text}, {"Column20", type text}, {"Column21", type text}, {"Column22", type text}, {"Column23", type text}, {"Column24", type text}, {"Column25", type text}}),
    #"Promoted Headers" = Table.PromoteHeaders(#"Change Type", [PromoteAllScalars=true]),
    #"Trimmed Text" = Table.TransformColumns(#"Promoted Headers",{{"Age", Text.Trim, type text}}),
    #"Changed Type" = Table.TransformColumnTypes(#"Trimmed Text",{{"Age", Int64.Type}}),
    #"Changed Type with Locale" = Table.TransformColumnTypes(#"Changed Type", {{"Age", type number}}, "en-US"),
    #"Trimmed Text1" = Table.TransformColumns(#"Changed Type with Locale",{{"Membership_Years", Text.Trim, type text}}),
    #"Changed Type with Locale1" = Table.TransformColumnTypes(#"Trimmed Text1", {{"Membership_Years", type number}}, "en-US"),
    #"Changed Type1" = Table.TransformColumnTypes(#"Changed Type with Locale1",{{"Login_Frequency", Int64.Type}, {"Session_Duration_Avg", type number}, {"Pages_Per_Session", type number}, {"Cart_Abandonment_Rate", type number}, {"Wishlist_Items", Int64.Type}, {"Total_Purchases", Int64.Type}, {"Average_Order_Value", type number}, {"Days_Since_Last_Purchase", Int64.Type}, {"Discount_Usage_Rate", type number}, {"Returns_Rate", type number}, {"Email_Open_Rate", type number}, {"Customer_Service_Calls", Int64.Type}, {"Product_Reviews_Written", Int64.Type}, {"Social_Media_Engagement_Score", type number}, {"Mobile_App_Usage", type number}, {"Payment_Method_Diversity", Int64.Type}, {"Lifetime_Value", type number}, {"Credit_Balance", type number}}),
    #"Trimmed Text2" = Table.TransformColumns(#"Changed Type1",{{"Churned", Text.Trim, type text}}),
    #"Cleaned Text" = Table.TransformColumns(#"Trimmed Text2",{{"Churned", Text.Clean, type text}}),
    #"Added Custom" = Table.AddColumn(#"Cleaned Text", "Custom", each if Text.Lower([Churned]) = "yes" or Text.Lower([Churned]) = "y" or [Churned] = "1" then true
else if Text.Lower([Churned]) = "no" or Text.Lower([Churned]) = "n" or [Churned] = "0" then false
else null),
    #"Changed Type2" = Table.TransformColumnTypes(#"Added Custom",{{"Custom", type logical}}),
    #"Removed Columns" = Table.RemoveColumns(#"Changed Type2",{"Churned"}),
    #"Renamed Columns" = Table.RenameColumns(#"Removed Columns",{{"Custom", "Churned"}}),
    #"Reordered Columns" = Table.ReorderColumns(#"Renamed Columns",{"Age", "Gender", "Country", "City", "Membership_Years", "Login_Frequency", "Session_Duration_Avg", "Pages_Per_Session", "Cart_Abandonment_Rate", "Wishlist_Items", "Total_Purchases", "Average_Order_Value", "Days_Since_Last_Purchase", "Discount_Usage_Rate", "Returns_Rate", "Email_Open_Rate", "Customer_Service_Calls", "Product_Reviews_Written", "Social_Media_Engagement_Score", "Mobile_App_Usage", "Payment_Method_Diversity", "Lifetime_Value", "Credit_Balance", "Churned", "Signup_Quarter"}),
    #"Changed Type3" = Table.TransformColumnTypes(#"Reordered Columns",{{"Signup_Quarter", type text}}),
    #"Changed Type4" = Table.TransformColumnTypes(#"Changed Type3",{{"Age", Int64.Type}}),
    #"Added Conditional Column" = Table.AddColumn(#"Changed Type4", "Customer Status", each if [Churned] = true then "Churned" else "Active"),
    #"Added Conditional Column1" = Table.AddColumn(#"Added Conditional Column", "Signup_Quarter_Sort", each if [Signup_Quarter] = "Q1" then 1 else if [Signup_Quarter] = "Q2" then 2 else if [Signup_Quarter] = "Q3" then 3 else if [Signup_Quarter] = "Q4" then 4 else 99),
    #"Added Custom1" = Table.AddColumn(#"Added Conditional Column1", "Custom", each [Email_Open_Rate] / 100),
    #"Renamed Columns1" = Table.RenameColumns(#"Added Custom1",{{"Custom", "Email_Open_Rate_Percent"}}),
    #"Changed Type5" = Table.TransformColumnTypes(#"Renamed Columns1",{{"Email_Open_Rate_Percent", type number}, {"Age", type text}, {"Days_Since_Last_Purchase", type text}, {"Login_Frequency", type text}, {"Session_Duration_Avg", type text}, {"Pages_Per_Session", type text}, {"Cart_Abandonment_Rate", type text}, {"Email_Open_Rate", type text}}),
    #"Replaced Value4" = Table.ReplaceValue(#"Changed Type5","",null,Replacer.ReplaceValue,{"Age", "Login_Frequency", "Session_Duration_Avg", "Pages_Per_Session", "Cart_Abandonment_Rate", "Days_Since_Last_Purchase", "Email_Open_Rate"}),
    #"Changed Type6" = Table.TransformColumnTypes(#"Replaced Value4",{{"Age", Int64.Type}, {"Days_Since_Last_Purchase", Int64.Type}, {"Login_Frequency", type number}, {"Session_Duration_Avg", type number}, {"Pages_Per_Session", type number}, {"Cart_Abandonment_Rate", type number}, {"Email_Open_Rate", type number}}),
    #"Added Custom2" = Table.AddColumn(#"Changed Type6", "Age_Clean", each if [Age] = null then null
else if [Age] < 18 or [Age] > 100 then null
else [Age]),
    #"Changed Type7" = Table.TransformColumnTypes(#"Added Custom2",{{"Age_Clean", Int64.Type}}),
    #"Removed Columns1" = Table.RemoveColumns(#"Changed Type7",{"Age"}),
    #"Renamed Columns2" = Table.RenameColumns(#"Removed Columns1",{{"Age_Clean", "Age"}}),
    #"Reordered Columns1" = Table.ReorderColumns(#"Renamed Columns2",{"Age", "Gender", "Country", "City", "Membership_Years", "Login_Frequency", "Session_Duration_Avg", "Pages_Per_Session", "Cart_Abandonment_Rate", "Wishlist_Items", "Total_Purchases", "Average_Order_Value", "Days_Since_Last_Purchase", "Discount_Usage_Rate", "Returns_Rate", "Email_Open_Rate", "Customer_Service_Calls", "Product_Reviews_Written", "Social_Media_Engagement_Score", "Mobile_App_Usage", "Payment_Method_Diversity", "Lifetime_Value", "Credit_Balance", "Churned", "Signup_Quarter", "Customer Status", "Signup_Quarter_Sort", "Email_Open_Rate_Percent"}),
    #"Added Custom3" = Table.AddColumn(#"Reordered Columns1", "Days_Clean", each if [Days_Since_Last_Purchase] = null then null
else if [Days_Since_Last_Purchase] < 0 then null
else [Days_Since_Last_Purchase]),
    #"Changed Type8" = Table.TransformColumnTypes(#"Added Custom3",{{"Days_Clean", Int64.Type}}),
    #"Removed Columns2" = Table.RemoveColumns(#"Changed Type8",{"Days_Since_Last_Purchase"}),
    #"Renamed Columns3" = Table.RenameColumns(#"Removed Columns2",{{"Days_Clean", "Days_Since_Last_Purchase"}}),
    #"Added Custom4" = Table.AddColumn(#"Renamed Columns3", "Age Group", each if [Age] = null then "Unknown"
else if [Age] <= 25 then "18–25"
else if [Age] <= 35 then "26–35"
else if [Age] <= 45 then "36–45"
else if [Age] <= 55 then "46–55"
else "56+"),
    #"Added Custom5" = Table.AddColumn(#"Added Custom4", "Age Group Sort", each if [Age] = null then 99
else if [Age] <= 25 then 1
else if [Age] <= 35 then 2
else if [Age] <= 45 then 3
else if [Age] <= 55 then 4
else 5),
    #"Changed Type9" = Table.TransformColumnTypes(#"Added Custom5",{{"Age Group Sort", Int64.Type}}),
    #"Added Custom6" = Table.AddColumn(#"Changed Type9", "Inactivity Segment", each if [Days_Since_Last_Purchase] = null then "Unknown"
else if [Days_Since_Last_Purchase] <= 30 then "0–30 days"
else if [Days_Since_Last_Purchase] <= 60 then "31–60 days"
else if [Days_Since_Last_Purchase] <= 90 then "61–90 days"
else "90+ days"),
    #"Added Custom7" = Table.AddColumn(#"Added Custom6", "Inactivity Segment Sort", each if [Days_Since_Last_Purchase] = null then 99
else if [Days_Since_Last_Purchase] <= 30 then 1
else if [Days_Since_Last_Purchase] <= 60 then 2
else if [Days_Since_Last_Purchase] <= 90 then 3
else 4),
    #"Added Custom8" = Table.AddColumn(#"Added Custom7", "Cart Abandonment Bucket", each if [Cart_Abandonment_Rate] = null then "Unknown"
else if [Cart_Abandonment_Rate] <= 20 then "0–20%"
else if [Cart_Abandonment_Rate] <= 40 then "21–40%"
else if [Cart_Abandonment_Rate] <= 60 then "41–60%"
else if [Cart_Abandonment_Rate] <= 80 then "61–80%"
else "81–100%"),
    #"Added Custom9" = Table.AddColumn(#"Added Custom8", "Cart Abandonment Bucket Sort", each if [Cart_Abandonment_Rate] = null then 99
else if [Cart_Abandonment_Rate] <= 20 then 1
else if [Cart_Abandonment_Rate] <= 40 then 2
else if [Cart_Abandonment_Rate] <= 60 then 3
else if [Cart_Abandonment_Rate] <= 80 then 4
else 5),
    #"Changed Type10" = Table.TransformColumnTypes(#"Added Custom9",{{"Cart Abandonment Bucket Sort", Int64.Type}, {"Inactivity Segment Sort", Int64.Type}}),
    #"Added Custom10" = Table.AddColumn(#"Changed Type10", "Social Engagement Segment", each if [Social_Media_Engagement_Score] = null then "Unknown"
else if [Social_Media_Engagement_Score] >= 70 then "High"
else if [Social_Media_Engagement_Score] >= 40 then "Medium"
else "Low"),
    #"Added Custom11" = Table.AddColumn(#"Added Custom10", "Social Engagement Segment Sort", each if [Social_Media_Engagement_Score] = null then 99
else if [Social_Media_Engagement_Score] >= 70 then 1
else if [Social_Media_Engagement_Score] >= 40 then 2
else 3),
    #"Added Custom12" = Table.AddColumn(#"Added Custom11", "Social Engagement Segment Sort logic", each if [Social Engagement Segment] = "Low" then 1
else if [Social Engagement Segment] = "Medium" then 2
else if [Social Engagement Segment] = "High" then 3
else 99),
    #"Changed Type11" = Table.TransformColumnTypes(#"Added Custom12",{{"Social Engagement Segment Sort logic", Int64.Type}}),
    #"Added Custom13" = Table.AddColumn(#"Changed Type11", "Churn Risk Segment", each if [Days_Since_Last_Purchase] = null then "Unknown"
else if [Days_Since_Last_Purchase] <= 30 then "Low"
else if [Days_Since_Last_Purchase] <= 60 then "Medium"
else if [Days_Since_Last_Purchase] <= 90 then "High"
else "Critical"),
    #"Added Custom14" = Table.AddColumn(#"Added Custom13", "Churn Risk Segment Sort", each if [Churn Risk Segment] = "Low" then 1
else if [Churn Risk Segment] = "Medium" then 2
else if [Churn Risk Segment] = "High" then 3
else if [Churn Risk Segment] = "Critical" then 4
else 99),
    #"Changed Type12" = Table.TransformColumnTypes(#"Added Custom14",{{"Churn Risk Segment Sort", Int64.Type}}),
    #"Added Custom15" = Table.AddColumn(#"Changed Type12", "Days Bucket", each if [Days_Since_Last_Purchase] = null then "Unknown"
else
    let
        bucketStart = Number.IntegerDivide([Days_Since_Last_Purchase], 10) * 10
    in
        Text.From(bucketStart) & "–" & Text.From(bucketStart + 9)),
    #"Added Custom16" = Table.AddColumn(#"Added Custom15", "Days Bucket Sort", each if [Days_Since_Last_Purchase] = null then 999999
else Number.IntegerDivide([Days_Since_Last_Purchase], 10) * 10),
    #"Changed Type13" = Table.TransformColumnTypes(#"Added Custom16",{{"Days Bucket Sort", Int64.Type}}),
    #"Removed Columns3" = Table.RemoveColumns(#"Changed Type13",{"Email_Open_Rate_Percent"}),
    #"Added Index" = Table.AddIndexColumn(#"Removed Columns3", "Index", 1, 1, Int64.Type),
    #"Renamed Columns4" = Table.RenameColumns(#"Added Index",{{"Index", "Customer_ID"}}),
    #"Removed Columns4" = Table.RemoveColumns(#"Renamed Columns4",{"Social Engagement Segment Sort"}),
#"Renamed Columns5" = Table.RenameColumns(#"Removed Columns4",{{"Churn Risk Segment", "Recency Segment"}, {"Churn Risk Segment Sort", "Recency Segment Sort"}}),
    #"Added Mobile App Segment" = Table.AddColumn(#"Renamed Columns5", "Mobile App Segment", each
        if [Mobile_App_Usage] = null then "Unknown"
        else if [Mobile_App_Usage] <= 10 then "Low"
        else if [Mobile_App_Usage] <= 25 then "Medium"
        else if [Mobile_App_Usage] <= 40 then "High"
        else "Very High", type text),
    #"Added Membership Segment" = Table.AddColumn(
        #"Added Mobile App Segment",
        "Membership Segment",
        each
            if [Membership_Years] = null then "Unknown"
            else if [Membership_Years] <= 1 then "0–1 year"
            else if [Membership_Years] <= 2 then "1–2 years"
            else if [Membership_Years] <= 4 then "2–4 years"
            else "4+ years",
        type text
    ),
    #"Added Membership Sort" = Table.AddColumn(
        #"Added Membership Segment",
        "Membership Sort",
        each
            if [Membership_Years] = null then 99
            else if [Membership_Years] <= 1 then 1
            else if [Membership_Years] <= 2 then 2
            else if [Membership_Years] <= 4 then 3
            else 4,
        Int64.Type
    ),
    #"Added Purchase Segment" = Table.AddColumn(
        #"Added Membership Sort",
        "Purchase Segment",
        each
            if [Total_Purchases] = null or [Total_Purchases] <= 0 then "Unknown / 0"
            else if [Total_Purchases] = 1 then "1 purchase"
            else if [Total_Purchases] <= 3 then "2-3 purchases"
            else if [Total_Purchases] <= 7 then "4-7 purchases"
            else "8+ purchases",
        type text
    ),
    #"Added Purchase Segment Sort" = Table.AddColumn(
        #"Added Purchase Segment",
        "Purchase Segment Sort",
        each
            if [Total_Purchases] = null or [Total_Purchases] <= 0 then 99
            else if [Total_Purchases] = 1 then 1
            else if [Total_Purchases] <= 3 then 2
            else if [Total_Purchases] <= 7 then 3
            else 4,
        Int64.Type
    ),
    #"Added Login Segment" = Table.AddColumn(
        #"Added Purchase Segment Sort",
        "Login Segment",
        each
            if [Login_Frequency] = null then "Unknown"
            else if [Login_Frequency] <= 4 then "Low"
            else if [Login_Frequency] <= 14 then "Medium"
            else "High",
        type text
    ),
    #"Added Login Segment Sort" = Table.AddColumn(
        #"Added Login Segment",
        "Login Segment Sort",
        each
            if [Login_Frequency] = null then 99
            else if [Login_Frequency] <= 4 then 1
            else if [Login_Frequency] <= 14 then 2
            else 3,
        Int64.Type
    ),
    #"Added High Risk Flag" = Table.AddColumn(
        #"Added Login Segment Sort",
        "High Risk Flag",
        each
            if [Cart_Abandonment_Rate] <> null and [Login_Frequency] <> null and [Cart_Abandonment_Rate] > 60 and [Login_Frequency] < 3 then 1
            else 0,
        Int64.Type
    ),
    #"Added LTV Segment" = Table.AddColumn(
        #"Added High Risk Flag",
        "LTV Segment",
        each
            if [Lifetime_Value] = null then null
            else if [Lifetime_Value] < 500 then "Low"
            else if [Lifetime_Value] < 1500 then "Mid"
            else if [Lifetime_Value] < 3000 then "High"
            else "VIP",
        type text
    )
in
    #"Added LTV Segment"
