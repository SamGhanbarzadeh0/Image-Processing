root = fileparts(fileparts(mfilename('fullpath')));
base = fullfile(root,'Chapter 2 - Image Thresholding');
folders = {'OTSU Binarization','Simple Mean Binarization','Wellner Thresholding','Bradley Thresholding'};
oldPath = path;
cleanup = onCleanup(@() path(oldPath));
for k = 1:numel(folders), addpath(fullfile(base,folders{k})); end

%% Histogram and Otsu
I = uint8([0 0 255 255]);
[BW,t,info] = OtsuThreshold(I);
assert(isequal(BW,logical([0 0 1 1])) && t >= 0 && t < 255);
assert(abs(sum(info.probability)-1)<1e-12);
assert(all(isfinite(info.betweenClassVariance)));
H = ComputeHistogram(uint16([0 65535]));
assert(numel(H)==65536 && H(1)==1 && H(end)==1);
H = ComputeHistogram([0 .5 1]);
assert(H(1)==1 && H(129)==1 && H(end)==1);
rgb = zeros(2,2,3,'uint8'); rgb(:,:,2)=255;
H = ComputeHistogram(rgb);
assert(iscell(H) && H{1}(1)==4 && H{2}(256)==4);
assert(~any(OtsuThreshold(zeros(4,'uint8')),'all'));
assert(all(OtsuThreshold(255*ones(4,'uint8')),'all'));
I = [0 .499 .502 1];
[BW,~,info] = OtsuThreshold(I);
assert(isequal(BW,floor(I*255+.5)>info.thresholdLevel));

%% Padding and rectangle sums
dirs = {'Pre','Post','Both'};
styles = {'zeros','ones','Replicate','Circular','Symmetric'};
cases = {uint8(7),uint8([1 2 3;4 5 6]),uint8(reshape(1:15,3,5))};
widths = {[0 0],[1 1],[3 4]};
for k=1:numel(cases)
    I=cases{k};
    for d=1:3
        for s=1:5
            for w=1:3
                style=styles{s}; value=lower(style);
                if strcmp(style,'zeros'),value=0;end
                if strcmp(style,'ones'),value=1;end
                assert(isequal(PadArray(I,widths{w},dirs{d},style),padarray(I,widths{w},value,lower(dirs{d}))));
            end
        end
    end
end
I=reshape(1:35,5,7)/35;
for d=1:3
    for s=3:5
        J=PadArray(I,[2 3],dirs{d},styles{s});
        M=ImageMean(J,2,3,dirs{d});
        if d==3,wr=5;wc=7;else,wr=3;wc=4;end
        for i=1:size(I,1)
            for j=1:size(I,2)
                block=J(i:i+wr-1,j:j+wc-1);
                assert(abs(M(i,j)-mean(block(:)))<2e-12);
            end
        end
    end
end
I=reshape(1:35,5,7); expected=zeros(size(I));
for i=1:size(I,1)
    for j=1:size(I,2),expected(i,j)=sum(I(1:i,1:j),'all');end
end
assert(isequal(IntegralImage(I),expected));
assert(isequal(IntegralImagePlus(I),expected));

%% Directional and local thresholds
I=reshape(mod(0:71,19),8,9)/18;
methods={'LR','RL','UD','DU'}; padTypes={'Rp','Cr','Sm'};
for m=1:4
    for s=1:3
        if m<=2,S=max(1,round(size(I,2)/8));pad=[0 S];
        else,S=max(1,round(size(I,1)/8));pad=[S 0];end
        if m==1||m==3,side='Pre';else,side='Post';end
        J=PadArray(I,pad,side,styles{s+2}); ref=false(size(I));
        for i=1:size(I,1)
            for j=1:size(I,2)
                total=0;
                for k=1:S
                    switch m
                        case 1,total=total+J(i,S+j-k);
                        case 2,total=total+J(i,j+k);
                        case 3,total=total+J(S+i-k,j);
                        case 4,total=total+J(i+k,j);
                    end
                end
                ref(i,j)=I(i,j)>.85*(total/S);
            end
        end
        opts=struct('Method',methods{m},'PadValue',padTypes{s});
        assert(isequal(WellnerImage(I,opts),ref));
        assert(all(WellnerImage(ones(8),opts),'all'));
        assert(~any(WellnerImage(zeros(8),opts),'all'));
    end
end
I=reshape(mod(0:63,13),8,8)/12;
for d=1:3
    for s=1:3
        J=PadArray(I,[1 1],dirs{d},styles{s+2});
        if d==3,w=3;else,w=2;end
        ref=false(size(I));
        for i=1:8
            for j=1:8
                block=J(i:i+w-1,j:j+w-1);
                ref(i,j)=I(i,j)>.8*mean(block(:));
            end
        end
        opts=struct('Direction',dirs{d},'PadValue',padTypes{s});
        assert(isequal(BradleyImage(I,opts),ref));
    end
end
[x,y]=meshgrid(1:64);
I=.65+.001*x+.001*y; I(:,30:33)=I(:,30:33)-.35;
for A={I,im2double(imread('cameraman.tif'))}
    img=A{1};
    masks={OtsuThreshold(img),LocalMeanThreshold(img,[4 4],'Both','Replicate'), ...
        WellnerImage(img,struct('Method','LR','PadValue','Rp')), ...
        BradleyImage(img,struct('Direction','Bo','PadValue','Rp','Sensitivity',.08))};
    for k=1:numel(masks),assert(islogical(masks{k}) && isequal(size(masks{k}),size(img)));end
end
BW=LocalMeanThreshold(I,[4 4],'Both','Replicate');
assert(~any(BW(:,30:33),'all') && all(BW(:,1:5),'all'));
fprintf('All thresholding tests passed.\n');
clear cleanup
