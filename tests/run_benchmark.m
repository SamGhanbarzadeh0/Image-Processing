root = fileparts(fileparts(mfilename('fullpath')));
base = fullfile(root,'Chapter 2 - Image Thresholding');
r = fullfile(base,'Results'); f = fullfile(base,'Figures');
if ~isfolder(r), mkdir(r); end
if ~isfolder(f), mkdir(f); end
oldPath = path;
cleanup = onCleanup(@() path(oldPath));
folders = {'OTSU Binarization','Simple Mean Binarization','Wellner Thresholding','Bradley Thresholding'};
for k=1:numel(folders),addpath(fullfile(base,folders{k}));end
methodNames = {'Otsu','Toolbox_Otsu','LocalMean_Zero','LocalMean_T012','Toolbox_Adaptive', ...
    'Wellner_LR','Wellner_RL','Wellner_UD','Wellner_DU','Bradley_Pre','Bradley_Post','Bradley_Both_T020','Bradley_Both_T008'};
caseI=cell(60,1); caseGT=cell(60,1); allMasks=cell(60,13);
rows=cell(780,18); id=0; k=0;
for geometry=1:5
    for illumination=1:3
        for contrast=1:2
            for replicate=1:2
                id=id+1;
                [I,G]=sampleImage(geometry,illumination,contrast,replicate);
                caseI{id}=I; caseGT{id}=G;
                for m=1:13
                    k=k+1; t=tic; P=segment(I,methodNames{m}); sec=toc(t);
                    assert(islogical(P) && isequal(size(P),size(G)));
                    allMasks{id,m}=P;
                    tp=nnz(P&G); fp=nnz(P&~G); tn=nnz(~P&~G); fn=nnz(~P&G);
                    dice=2*tp/(2*tp+fp+fn); iou=tp/(tp+fp+fn);
                    sens=tp/(tp+fn); spec=tn/(tn+fp);
                    rows(k,:)={id,geometry,illumination,contrast,replicate,methodNames{m},'PASS','',tp,fp,tn,fn,dice,iou,sens,spec,(sens+spec)/2,sec};
                end
            end
        end
    end
end
T=cell2table(rows,'VariableNames',{'CaseID','Geometry','Illumination','Contrast','Replicate','Method','Status','ErrorID','TP','FP','TN','FN','Dice','IoU','Sensitivity','Specificity','BalancedAccuracy','Seconds'});
writetable(T,fullfile(r,'matched_metrics.csv'));
S=cell(13,8);
for m=1:13
    a=T(strcmp(T.Method,methodNames{m}),:);
    S(m,:)={methodNames{m},height(a),0,mean(a.Dice),median(a.Dice),min(a.Dice),mean(a.IoU),median(a.Seconds)};
end
summary=cell2table(S,'VariableNames',{'Method','SuccessCount','ErrorCount','MeanDice','MedianDice','MinDice','MeanIoU','MedianSeconds'});
writetable(summary,fullfile(r,'method_summary.csv'));
save(fullfile(r,'matched_arrays.mat'),'caseI','caseGT','allMasks','methodNames','-v7');

for light=1:3
    id=(light-1)*4+1;
    fig=figure('Visible','off','Color','w','Position',[50 50 1500 1150]);
    layout=tiledlayout(4,4,'TileSpacing','compact','Padding','compact');
    nexttile;imshow(caseI{id});title('Input');
    nexttile;imshow(~caseGT{id});title('Reference mask');
    for m=1:13
        nexttile;imshow(~allMasks{id,m});
        a=T(T.CaseID==id & strcmp(T.Method,methodNames{m}),:);
        title({label(methodNames{m}),sprintf('Dice %.3f',a.Dice)},'FontSize',10);
    end
    title(layout,sprintf('Synthetic image: illumination %d',light));
    exportgraphics(fig,fullfile(f,sprintf('case_light_%d.png',light)),'Resolution',150);
    close(fig);
end

candidates={'cameraman.tif','coins.png','rice.png','peppers.png','saturn.png','printedtext.png','pout.tif','liftingbody.png'};
names=methodNames([1 2 3 4 5 6 8 12 13]);
inputData=cell(8,1); resultMasks=cell(8,9);
manifest=cell(8,6); records=cell(72,9); k=0;
for i=1:8
    file=which(candidates{i}); assert(~isempty(file),candidates{i});
    A=imread(file);
    dimensions=sprintf('%dx%d',size(A,1),size(A,2));
    if size(A,3)==3,A=rgb2gray(A);end
    I=im2double(A);
    if max(size(I))>256,I=imresize(I,256/max(size(I)));end
    I=min(max(I,0),1); % Keep interpolated intensities in the histogram range.
    inputData{i}=I;
    rel=erase(file,[matlabroot filesep]);
    manifest(i,:)={candidates{i},'LOADED',rel,dimensions,size(I,1),size(I,2)};
    fig=figure('Visible','off','Color','w','Position',[50 50 1500 1000]);
    layout=tiledlayout(3,4,'TileSpacing','compact','Padding','compact');
    nexttile;imshow(I);title('Input');
    for m=1:9
        k=k+1; t=tic; P=segment(I,names{m}); sec=toc(t);
        resultMasks{i,m}=P;
        records(k,:)={candidates{i},names{m},'PASS','',size(I,1),size(I,2),nnz(P)/numel(P),bwconncomp(P,8).NumObjects,sec};
        nexttile;imshow(~P);title(label(names{m}),'FontSize',10);
    end
    title(layout,candidates{i},'Interpreter','none');
    [~,stem]=fileparts(candidates{i});
    exportgraphics(fig,fullfile(f,['native_' stem '.png']),'Resolution',140);close(fig);
end
writetable(cell2table(manifest,'VariableNames',{'Filename','Status','InstalledPath','OriginalDimensions','Height','Width'}),fullfile(r,'native_image_manifest.csv'));
writetable(cell2table(records,'VariableNames',{'Image','Method','Status','ErrorID','Height','Width','ForegroundFraction','Components8','Seconds'}),fullfile(r,'native_method_results.csv'));
save(fullfile(r,'native_image_arrays.mat'),'inputData','resultMasks','candidates','names','-v7');

I=im2double(imread('printedtext.png'));if size(I,3)==3,I=rgb2gray(I);end
selected=methodNames([1 4 12 5]);
fig=figure('Visible','off','Color','w','Position',[50 50 1250 800]);
layout=tiledlayout(2,3,'TileSpacing','compact','Padding','compact');
nexttile;imshow(I);title('Input');
for m=1:4,nexttile;imshow(~segment(I,selected{m}));title(label(selected{m}));end
title(layout,'Printed text');exportgraphics(fig,fullfile(f,'printedtext_comparison.png'),'Resolution',160);close(fig);

fid=fopen(fullfile(r,'environment.txt'),'w');
fprintf(fid,'MATLAB: %s\nOS: %s\n60 synthetic images (128 x 128); 13 configurations\n8 MATLAB sample images; 9 configurations\n',version,computer);fclose(fid);
fid=fopen(fullfile(r,'native_image_notes.txt'),'w');
fprintf(fid,'The MATLAB sample images have no reference masks. Foreground fraction and eight-connected component count describe each segmentation.\n');fclose(fid);
fid=fopen(fullfile(f,'README.md'),'w');
fprintf(fid,'# Thresholding figures\n\nThe synthetic panels include reference masks and Dice scores. The sample-image panels show the segmentation of MATLAB example images.\n\n');
for light=1:3,fprintf(fid,'![Illumination %d](case_light_%d.png)\n\n',light,light);end
for i=1:8,[~,stem]=fileparts(candidates{i});fprintf(fid,'![%s](native_%s.png)\n\n',stem,stem);end
fprintf(fid,'![Printed text](printedtext_comparison.png)\n');fclose(fid);

fid=fopen(fullfile(base,'README.md'),'w');
fprintf(fid,'# Chapter 2 - Image Thresholding\n\nGlobal and adaptive thresholding of grayscale images in MATLAB. The experiments compare the intensity histogram with rectangular and directional local means.\n\n');
fprintf(fid,'## Methods\n\n| Method | Reference intensity |\n|---|---|\n| [Otsu](OTSU%%20Binarization/README.md) | Global histogram |\n| [Local mean](Simple%%20Mean%%20Binarization/README.md) | Rectangular neighborhood |\n| [Wellner](Wellner%%20Thresholding/README.md) | Directional neighborhood |\n| [Bradley](Bradley%%20Thresholding/README.md) | Integral-image local mean |\n\n');
fprintf(fid,'## Results\n\nThe experiment uses 60 synthetic images (128 x 128), crossing five foreground geometries with three illumination profiles, two contrast/noise settings, and two deterministic noise realizations. All 13 configurations use the same images. The foreground masks are compared using Dice and intersection over union (IoU).\n\n');
fprintf(fid,'| Configuration | Mean Dice | Minimum Dice | Mean IoU |\n|---|---:|---:|---:|\n');
for m=1:13,fprintf(fid,'| %s | %.4f | %.4f | %.4f |\n',label(methodNames{m}),summary.MeanDice(m),summary.MinDice(m),summary.MeanIoU(m));end
fprintf(fid,'\nThe centered Bradley window gives mean Dice %.4f at T=0.08 and %.4f at T=0.20. The corresponding values for the local mean are %.4f at s=0.12 and %.4f at s=0.\n\n',summary.MeanDice(13),summary.MeanDice(12),summary.MeanDice(4),summary.MeanDice(3));
fprintf(fid,'![Synthetic thresholding comparison](Figures/case_light_2.png)\n\n![Cameraman](Figures/native_cameraman.png)\n\n![Printed text](Figures/printedtext_comparison.png)\n\n');
fprintf(fid,'See the [figure gallery](Figures/README.md), [method summary](Results/method_summary.csv), [per-image metrics](Results/matched_metrics.csv), [synthetic arrays](Results/matched_arrays.mat), and [sample-image measurements](Results/native_method_results.csv). The [sample-image arrays](Results/native_image_arrays.mat) contain inputs and masks.\n\n');
fprintf(fid,'## Run\n\nMATLAB R2024a with Image Processing Toolbox. Open a method folder and run its project script, or run the experiment from the repository root:\n\n    run(''tests/run_tests.m'')\n    run(''tests/run_benchmark.m'')\n\n');
fprintf(fid,'## Limitations\n\nThe synthetic images contain predefined shapes and illumination fields. Sensitivity settings are fixed, including the previously selected centered Bradley setting. The eight sample images have no reference masks; the reported segmentation measures are descriptive. Runtime depends on the computing environment.\n\n');
fprintf(fid,'## References\n\n1. Otsu, N. (1979). A threshold selection method from gray-level histograms. *IEEE Transactions on Systems, Man, and Cybernetics*, 9(1), 62-66. https://doi.org/10.1109/TSMC.1979.4310076\n2. Wellner, P. D. (1993). Adaptive thresholding for the DigitalDesk. EuroPARC Technical Report EPC-93-110.\n3. Bradley, D., & Roth, G. (2007). Adaptive thresholding using the integral image. *Journal of Graphics Tools*, 12(2), 13-21. https://doi.org/10.1080/2151237X.2007.10129236\n');
fclose(fid);
disp(summary)
fprintf('Computed %d synthetic and %d sample-image segmentations.\n',height(T),size(records,1));
clear cleanup

function [I,G]=sampleImage(g,l,c,seed)
[x,y]=meshgrid(linspace(-1,1,128));
switch g
    case 1,G=abs(x)<.13 & abs(y)<.75 | abs(x-.45)<.07 & abs(y)<.5;
    case 2,G=(x+.35).^2+(y+.25).^2<.22^2 | (x-.38).^2+(y-.3).^2<.28^2;
    case 3,d=sqrt(x.^2+y.^2); G=d>.3 & d<.48;
    case 4,G=abs(x)<.75 & abs(y)<.75 & mod(floor((x+1)*4)+floor((y+1)*4),2)==0;
    case 5,G=abs(y)<.65 & (abs(x+.55)<.045 | abs(x)<.06 | abs(x-.55)<.045) | abs(x)<.7 & (abs(y-.4)<.045 | abs(y+.4)<.045);
end
switch l
    case 1,B=.72+zeros(size(x));
    case 2,B=.68+.24*x;
    case 3,B=.78-.28*(x.^2+y.^2)/2+.10*sin(pi*y);
end
depth=[.32 .17]; sigma=[.012 .025];
rng(100*g+10*l+2*c+seed,'twister');
I=min(max(B-depth(c)*double(G)+sigma(c)*randn(size(x)),0),1);
end

function P=segment(I,n)
radius=max([1 1],round(size(I)/16));
switch n
    case 'Otsu', BW=OtsuThreshold(I);
    case 'Toolbox_Otsu', BW=imbinarize(I,graythresh(I));
    case 'LocalMean_Zero',BW=LocalMeanThreshold(I,radius,'Both','Replicate',0);
    case 'LocalMean_T012',BW=LocalMeanThreshold(I,radius,'Both','Replicate',.12);
    case 'Toolbox_Adaptive',BW=imbinarize(I,adaptthresh(I,.5,'Statistic','mean','NeighborhoodSize',[17 17],'ForegroundPolarity','dark'));
    otherwise
        if startsWith(n,'Wellner_')
            BW=WellnerImage(I,struct('Method',extractAfter(n,'Wellner_'),'PadValue','Rp'));
        else
            switch n
                case 'Bradley_Pre',d='Pr';s=.20;
                case 'Bradley_Post',d='Po';s=.20;
                case 'Bradley_Both_T020',d='Bo';s=.20;
                case 'Bradley_Both_T008',d='Bo';s=.08;
            end
            BW=BradleyImage(I,struct('Direction',d,'PadValue','Rp','Sensitivity',s));
        end
end
P=~BW;
end

function s=label(n)
switch n
    case 'Toolbox_Otsu',s='MATLAB Otsu';
    case 'Toolbox_Adaptive',s='MATLAB adaptive mean';
    case 'LocalMean_Zero',s='Local mean (s=0)';
    case 'LocalMean_T012',s='Local mean (s=0.12)';
    case 'Bradley_Both_T020',s='Bradley Both (T=0.20)';
    case 'Bradley_Both_T008',s='Bradley Both (T=0.08)';
    otherwise,s=strrep(n,'_',' ');
end
end
