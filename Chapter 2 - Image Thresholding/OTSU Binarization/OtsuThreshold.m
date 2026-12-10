function [BW, threshold, details] = OtsuThreshold(I)
%OTSUTHRESHOLD Maximize between-class variance; BW marks the brighter class.
validateattributes(I,{'numeric','logical'},{'2d','nonempty','real'},mfilename,'I');
H=ComputeHistogram(I);
prob=double(H(:))/sum(H);
L=numel(prob);
levels=(0:L-1)';
omega=cumsum(prob);
mu=cumsum(levels.*prob);
muTotal=mu(end);
variance=zeros(L,1);
valid=omega>0 & omega<1;
variance(valid)=(muTotal*omega(valid)-mu(valid)).^2 ./ ...
    (omega(valid).*(1-omega(valid)));
[peak,idx]=max(variance);
thresholdLevel=idx-1; % Lowest-index tie rule
if isa(I,'single') || isa(I,'double')
    % Apply the same quantization used to build the histogram.
    threshold=(thresholdLevel+0.5)/255;
    BW=floor(double(I)*255+0.5)>thresholdLevel;
else
    threshold=thresholdLevel;
    BW=double(I)>thresholdLevel;
end
details=struct('histogram',H,'probability',prob, ...
    'levels',levels,'cumulativeProbability',omega, ...
    'betweenClassVariance',variance,'peakVariance',peak, ...
    'thresholdLevel',thresholdLevel);
end
