function []=ToWoSp (varargin)

%Kann bisher nur Zahlen
%First input is the Category (for example 'Transmission'
Category=varargin{1};

Path=gcb();
Path=strrep(Path,'/','_')
Path=strrep(Path,' ','')

%Get length
LengthofInputs=length(varargin)

%Name Value
for i=2:2:LengthofInputs
    Name=varargin{i}
    
    ValueStr=strcat('[',num2str(varargin{i+1}),']')
    
    Structpath = strcat(Category,'.', Path,'.', Name);
    
    
    evalin('base', strcat(Structpath,'=',ValueStr))
end
    


