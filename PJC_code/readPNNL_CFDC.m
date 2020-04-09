function DAT=readPNNL_CFDC(filename)
% read Gouriha's file!

fid=fopen(filename);

% skip 11 lines
for i=1:11 fgetl(fid); end

% read in the records
i=1;
while ~feof(fid)
    
    % read a line:
    str=fgetl(fid);
    
    % extract the date
    DAT(i).date=datenum(str(end-10:end));
    for j=1:4 fgetl(fid);end % skip 4 lines
    
    % read in records
    for j=1:3
        C=fgetl(fid);
        [DAT(i).source(j),...
        DAT(i).Time(j),...
        DAT(i).SSw(j),...
        DAT(i).Scan(j),...
        DAT(i).Temp(j),...
        DAT(i).ciTemp(j),...
        DAT(i).TimeInt(j),...
        DAT(i).ResTime(j),...
        DAT(i).ciSSw(j),...
        DAT(i).INP(j),...
        DAT(i).ciINP(j)]=strread(C,'%s %f %f %f %f %f %f %f %f %f %f');
    end
    for j=1:4 fgetl(fid);end; % skip some lines
   
    i=i+1;
    
end



fclose(fid);


