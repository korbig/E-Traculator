function s= slip(FrontAxleSpeed_km_h_,GPSSpeed_km_h_)
s=(FrontAxleSpeed_km_h_-GPSSpeed_km_h_)./FrontAxleSpeed_km_h_;
s(isnan(s))=0;
s(isinf(s))=0;
end