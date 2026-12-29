function export_demos()
folder=fullfile('generated','media');
if ~isfolder(folder), mkdir(folder); end
check_geometry
for id=["Nominal","D5"]
    animate_furuta(fullfile('results','matlab',id+".mat"),fullfile(folder,id+".mp4"));
end
end
