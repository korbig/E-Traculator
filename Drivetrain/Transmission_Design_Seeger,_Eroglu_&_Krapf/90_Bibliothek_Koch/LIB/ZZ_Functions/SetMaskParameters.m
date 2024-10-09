function SetMaskParameters ()



%Excel zu CELL TODO

[num,txt,raw] = xlsread('PARAMETER.xls')


CELL={};
CELL=raw;
for i=1:(length(CELL))
    CELL{i,4}=num2str(CELL{i,4})
end

%Herausfinden wie viele Paare es gibt. Vergleich von Aktuellem String und
%String der nächsten Spalte. Wenn ungleich wird Paarzaehler um 1 erhöht
Paarzaehler=1
for i=1:(length(CELL)-1)
    if strcmp(CELL{i,1},CELL{i+1,1})==0
        Paarzaehler=Paarzaehler+1
    end 
end
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

   
   
%Erstellen der CELL WRITE mit den Übergabewerten und Adress mit den Paths

%Alternativ geht auch set_param('Auto_Bus_Ford_Focus/Battery/HV Pack Easy', 'Cells_Parallel', '5')
%Also set_param('Path','Variable','Wert')

K=0
for j=1:Paarzaehler
    
   Value=CELL{j+K,4}
   Path=CELL{j+K,1}
   
  
   while (strcmp(CELL{j+K,1},CELL{j+K+1,1})==1)
       Value=[Value '|' CELL{j+K+1,4}]
       K=K+1
       if (j+K+1) > length(CELL)
           break
       
   end
   end
   WRITE{j}=[Value]
   ADRESS{j}=[Path]
    
end


%
for i=1:Paarzaehler
    set_param(ADRESS{i},'MaskValueString', WRITE{i})
end
    

end
