function []= WriteParaFile (Model)

%% Get All Parameters

PARADATA=GetMaskParameters(Model)

%% Write MatFile

%Öffnen eines MatFiles
fileID=fopen(['Parameterfile_' Model '.m'], 'w')


%Header for Parafile
Header=['%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%' '\n%%%%%%%%%%%%%%%%%%%%\t\tParameter File for ' Model '\t\t%%%%%%%%%%%%%%%%%%%%\n%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%' '\n\n'];
fprintf(fileID,Header);


LenghtPARADATA = length(PARADATA);

BlocknameOld='';


for i=1:LenghtPARADATA
    
Blockname=PARADATA{i,1};

%Write Blockheader if Parameters of new Blocks are written
if (strcmp(Blockname,BlocknameOld)==0)
    Blockheader=['\n%%%% ' Blockname '\n\n'];
    fprintf(fileID,Blockheader);
end

Paradescription=PARADATA{i,2};

Paravar=PARADATA{i,3};

Paravalue=PARADATA{i,4};

%check if string starts with '
if strcmp(Paravalue(1),'''')
    ParavalueText=strcat(Paravalue,');\n\n')
else
    ParavalueText=strcat('''',num2str(Paravalue),''');\n\n')
end

InitText=strcat('\t%% ',Paradescription,'\n\t','set_param(''',Blockname,''',''',Paravar,''',',ParavalueText);

fprintf(fileID,InitText);

BlocknameOld=Blockname;
end


fclose(fileID);

end