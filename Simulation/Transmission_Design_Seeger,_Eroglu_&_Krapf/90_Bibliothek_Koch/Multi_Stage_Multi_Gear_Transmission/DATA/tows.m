function []=ToWoSp(Category, )
ws='base'

WSVAR=strcat('Transmission.',gcb(),'.Eff_Load')
WSVAR=strrep(WSVAR,'/','_')
WSVAR=strrep(WSVAR,' ','')
%assignin(ws,WSVAR,Eff_Load)

WSVAR=strcat('Transmission.',gcb(),'.Eff_Load')

C  = {WSVAR}
assignin('base', 'temp', Eff_Load);
cellfun(@(x)  evalin('base',[WSVAR  '=temp']),C)

evalin('base','A.B=1');

setfield('base', WSVAR, 3)
evalin('base', 'A.B=[2 3]')

ends