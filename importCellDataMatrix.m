function dataStruct = importCellDataMatrix(filename)
    % Read the file as a table with text data
    raw = readcell(filename);

    % Extract time column and data columns (skip first two rows)
    timeCol = raw(3:end, 1);
    dataCols = raw(3:end, 2:end);  % exclude time column

    % Convert time column
    time = str2double(string(timeCol));

    % Preallocate numeric matrix for values
    numRows = size(dataCols, 1);
    numCols = size(dataCols, 2);
    values = nan(numRows, numCols);  % Initialize with NaNs

    % Convert each cell to number if possible
    for i = 1:numRows
        for j = 1:numCols
            val = dataCols{i, j};
            if ischar(val) || isstring(val)
                num = str2double(val);
            else
                num = val;
            end
            values(i, j) = num;
        end
    end

    % Output struct
    dataStruct = struct();
    dataStruct.time = time;
    dataStruct.values = values;
end