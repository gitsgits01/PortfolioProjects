-- Cleaning data in SQL Queries

SELECT *
FROM [Nashville Housing]

-- Standardize Data format

SELECT SaleDateConverted
FROM PortfolioProject.dbo.[Nashville Housing]

ALTER TABLE [Nashville Housing]
Add SaleDateConverted Date


Update [Nashville Housing]
SET SaleDateConverted = Convert(Date,SaleDate)



-- Populate property Address data

SELECT *
FROM PortfolioProject.dbo.[Nashville Housing]
ORDER BY ParcelID

SELECT a.ParcelID, a.PropertyAddress,b.ParcelID, b.PropertyAddress, ISNULL(a.PropertyAddress,b.PropertyAddress)
FROM PortfolioProject.dbo.[Nashville Housing] a
JOIN [Nashville Housing] b
	ON a.ParcelID = b.ParcelID
	AND a.[UniqueID ] <> b.[UniqueID ]
WHERE a.PropertyAddress is null

UPDATE a
SET PropertyAddress = ISNULL(a.PropertyAddress,b.PropertyAddress)
FROM PortfolioProject.dbo.[Nashville Housing] a
JOIN [Nashville Housing] b
	ON a.ParcelID = b.ParcelID
	AND a.[UniqueID ] <> b.[UniqueID ]
WHERE a.PropertyAddress is null



-- Breaking out Address into individual columns (Address, City, State)

 SELECT PropertyAddress
 FROM [Nashville Housing]

 SELECT 
 SUBSTRING (PropertyAddress, 1,CHARINDEX(',', PropertyAddress) -1 ) as Address,
 SUBSTRING (PropertyAddress,CHARINDEX(',', PropertyAddress) +1 ,LEN(PropertyAddress)) as city
 FROM [Nashville Housing]

 ALTER TABLE [Nashville Housing]
 ADD PropertySplitAddress Nvarchar(255)

 UPDATE [Nashville Housing]
 SET PropertySplitAddress =  SUBSTRING (PropertyAddress, 1,CHARINDEX(',', PropertyAddress) -1 )

 ALTER TABLE [Nashville Housing]
 ADD PropertySplitCity nvarchar(255)

 UPDATE [Nashville Housing]
 SET PropertySplitCity =  SUBSTRING (PropertyAddress,CHARINDEX(',', PropertyAddress) +1 ,LEN(PropertyAddress))

 SELECT *
 FROM [Nashville Housing]




 
 SELECT OwnerAddress
 FROM [Nashville Housing]

 SELECT 
 PARSENAME(REPLACE(OwnerAddress, ',', '.'),3),
 PARSENAME(REPLACE(OwnerAddress, ',', '.'),2),
 PARSENAME(REPLACE(OwnerAddress, ',', '.'),1)
 FROM [Nashville Housing]


 ALTER TABLE [Nashville Housing]
 Add OwnerSplitAddress Nvarchar(255)

 UPDATE [Nashville Housing]
 SET OwnerSplitAddress = PARSENAME(REPLACE(OwnerAddress, ',', '.'),3)

  ALTER TABLE [Nashville Housing]
 Add OwnerSplitCity Nvarchar(255)

 UPDATE [Nashville Housing]
 SET OwnerSplitCity = PARSENAME(REPLACE(OwnerAddress, ',', '.'),2)


  ALTER TABLE [Nashville Housing]
 Add OwnerSplitState Nvarchar(255)

 UPDATE [Nashville Housing]
 SET OwnerSplitState = PARSENAME(REPLACE(OwnerAddress, ',', '.'),1)

 SELECT *
 FROM [Nashville Housing]

 SELECT OwnerSplitAddress, OwnerSplitCity, OwnerSplitState
 FROM [Nashville Housing]



-- Change Y and N to Yes and No in " sold as vacant" field

 SELECT *
 FROM [Nashville Housing]

  SELECT DISTINCT (SoldAsVacant), COUNT(SoldAsVacant)
 FROM [Nashville Housing]
 GROUP BY SoldAsVacant
 ORDER BY 2

 SELECT SoldAsVacant,
 CASE
	WHEN SoldAsVacant = 'Y' THEN 'Yes'
	WHEN SoldAsVacant = 'N' THEN 'No'
	ELSE SoldAsVacant
 END
 FROM [Nashville Housing]

 UPDATE [Nashville Housing]
 SET SoldAsVacant = CASE
	WHEN SoldAsVacant = 'Y' THEN 'Yes'
	WHEN SoldAsVacant = 'N' THEN 'No'
	ELSE SoldAsVacant
 END


-- Remove Duplications
WITH row_numCTE as 
(
SELECT *,
	ROW_NUMBER() over (
		PARTITION BY ParcelID,
		SalePrice,
		SaleDate,
		LegalReference
		ORDER BY UniqueID
		) row_num
FROM [Nashville Housing]
)

SELECT *
FROM row_numCTE
WHERE row_num > 1



SELECT *,
	ROW_NUMBER() over (
		PARTITION BY ParcelID,
		SalePrice,
		SaleDate,
		LegalReference
		ORDER BY UniqueID
		) row_num
FROM [Nashville Housing]



-- Delete Unused Columns

SELECT *
FROM [Nashville Housing]

ALTER TABLE [Nashville Housing]
DROP Column OwnerAddress, propertyAddress, TaxDistrict

ALTER TABLE [Nashville Housing]
DROP Column SaleDate