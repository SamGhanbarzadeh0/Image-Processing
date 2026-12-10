function [BW, localMean] = LocalMeanThreshold(I, radius, direction, paddingType, sensitivity)
%LOCALMEANTHRESHOLD Compare intensity with (1-sensitivity) times its local mean.
% BW marks the bright background; sensitivity defaults to 0.12.
validateattributes(I,{'numeric','logical'}, ...
    {'2d','nonempty','real','finite'},mfilename,'I');
validateattributes(radius,{'numeric'}, ...
    {'vector','numel',2,'nonnegative','integer','finite'},mfilename,'radius');
if nargin<5 || isempty(sensitivity), sensitivity=0.12; end
validateattributes(sensitivity,{'numeric'}, ...
    {'scalar','>=',0,'<',1,'finite'},mfilename,'sensitivity');
direction=validatestring(direction,{'Pre','Post','Both'},mfilename,'direction');
paddingType=validatestring(paddingType, ...
    {'zeros','ones','Replicate','Circular','Symmetric'},mfilename,'paddingType');
radius=double(radius(:)');
J=PadArray(I,radius,direction,paddingType);
localMean=ImageMean(J,radius(1),radius(2),direction);
assert(isequal(size(localMean),size(I)), ...
    'LocalMeanThreshold:IncorrectShape','The returned mean map must match the input.');
BW=double(I)>=(1-double(sensitivity))*localMean;
end
