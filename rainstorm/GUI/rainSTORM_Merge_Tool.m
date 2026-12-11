function varargout = rainSTORM_Merge_Tool(varargin)
% RAINSTORM_MERGE_TOOL MATLAB code for rainSTORM_Merge_Tool.fig
%      RAINSTORM_MERGE_TOOL, by itself, creates a new RAINSTORM_MERGE_TOOL or raises the existing
%      singleton*.
%
%      H = RAINSTORM_MERGE_TOOL returns the handle to a new RAINSTORM_MERGE_TOOL or the handle to
%      the existing singleton*.
%
%      RAINSTORM_MERGE_TOOL('CALLBACK',hObject,eventData,handles,...) calls the local
%      function named CALLBACK in RAINSTORM_MERGE_TOOL.M with the given input arguments.
%
%      RAINSTORM_MERGE_TOOL('Property','Value',...) creates a new RAINSTORM_MERGE_TOOL or raises the
%      existing singleton*.  Starting from the left, property value pairs are
%      applied to the GUI before rainSTORM_Merge_Tool_OpeningFcn gets called.  An
%      unrecognized property name or invalid value makes property application
%      stop.  All inputs are passed to rainSTORM_Merge_Tool_OpeningFcn via varargin.
%
%      *See GUI Options on GUIDE's Tools menu.  Choose "GUI allows only one
%      instance to run (singleton)".
%
% See also: GUIDE, GUIDATA, GUIHANDLES

% Edit the above text to modify the response to help rainSTORM_Merge_Tool

% Last Modified by GUIDE v2.5 05-Jun-2015 16:44:59

% Begin initialization code - DO NOT EDIT
gui_Singleton = 1;
gui_State = struct('gui_Name',       mfilename, ...
                   'gui_Singleton',  gui_Singleton, ...
                   'gui_OpeningFcn', @rainSTORM_Merge_Tool_OpeningFcn, ...
                   'gui_OutputFcn',  @rainSTORM_Merge_Tool_OutputFcn, ...
                   'gui_LayoutFcn',  [] , ...
                   'gui_Callback',   []);
if nargin && ischar(varargin{1})
    gui_State.gui_Callback = str2func(varargin{1});
end

if nargout
    [varargout{1:nargout}] = gui_mainfcn(gui_State, varargin{:});
else
    gui_mainfcn(gui_State, varargin{:});
end
% End initialization code - DO NOT EDIT


% --- Executes just before rainSTORM_Merge_Tool is made visible.
function rainSTORM_Merge_Tool_OpeningFcn(hObject, eventdata, handles, varargin)
% This function has no output args, see OutputFcn.
% hObject    handle to figure
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)
% varargin   command line arguments to rainSTORM_Merge_Tool (see VARARGIN)

% Choose default command line output for rainSTORM_Merge_Tool
handles.output = hObject;

if length(varargin)>1
    set(hObject, 'Name', strcat('rainSTORM Merge Tool ',' (', varargin{2}, ')'));
end
handles.params=varargin{1};

handles.Channel_names = arrayfun(...
    @(x)handles.params.ch_data{x,1}.channel_name,...
    1:length(handles.params.ch_data),...
    'UniformOutput',0)';

% Fill Channel names
set(handles.popupmenu_Channel_Select_1,'String',handles.Channel_names);
set(handles.popupmenu_Channel_Select_2,'String',handles.Channel_names);
set(handles.popupmenu_Channel_Select_3,'String',handles.Channel_names);

% length(handles.params.ch_data{get(handles.popupmenu_Channel_Select_1,'Value'), 1}.reviewer)

% Fill Recon_names from Channel_names values
set(handles.popupmenu_Recon_Select_1,'String',arrayfun(@(x)handles.params.ch_data{get(handles.popupmenu_Channel_Select_1,'Value'),1}.reviewer{x, 1}.recon_name, 1:length(handles.params.ch_data{get(handles.popupmenu_Channel_Select_1,'Value'), 1}.reviewer), 'UniformOutput',0));
set(handles.popupmenu_Recon_Select_2,'String',arrayfun(@(x)handles.params.ch_data{get(handles.popupmenu_Channel_Select_2,'Value'),1}.reviewer{x, 1}.recon_name, 1:length(handles.params.ch_data{get(handles.popupmenu_Channel_Select_2,'Value'), 1}.reviewer), 'UniformOutput',0));
set(handles.popupmenu_Recon_Select_3,'String',arrayfun(@(x)handles.params.ch_data{get(handles.popupmenu_Channel_Select_3,'Value'),1}.reviewer{x, 1}.recon_name, 1:length(handles.params.ch_data{get(handles.popupmenu_Channel_Select_3,'Value'), 1}.reviewer), 'UniformOutput',0));

% Update handles structure
guidata(hObject, handles);

% UIWAIT makes rainSTORM_Merge_Tool wait for user response (see UIRESUME)
% uiwait(handles.figure1);


% --- Outputs from this function are returned to the command line.
function varargout = rainSTORM_Merge_Tool_OutputFcn(hObject, eventdata, handles) 
% varargout  cell array for returning output args (see VARARGOUT);
% hObject    handle to figure
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Get default command line output from handles structure
varargout{1} = handles.output;


% --- Executes on selection change in popupmenu_Channel_Select_1.
function popupmenu_Channel_Select_1_Callback(hObject, eventdata, handles)
% hObject    handle to popupmenu_Channel_Select_1 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hints: contents = cellstr(get(hObject,'String')) returns popupmenu_Channel_Select_1 contents as cell array
%        contents{get(hObject,'Value')} returns selected item from popupmenu_Channel_Select_1
set(handles.popupmenu_Recon_Select_1,'String',arrayfun(@(x)handles.params.ch_data{get(handles.popupmenu_Channel_Select_1,'Value'),1}.reviewer{x, 1}.recon_name, 1:length(handles.params.ch_data{get(handles.popupmenu_Channel_Select_1,'Value'), 1}.reviewer), 'UniformOutput',0));
set(handles.popupmenu_Recon_Select_1,'Value', 1.0);


% --- Executes during object creation, after setting all properties.
function popupmenu_Channel_Select_1_CreateFcn(hObject, eventdata, handles)
% hObject    handle to popupmenu_Channel_Select_1 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: popupmenu controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end


% --- Executes on selection change in popupmenu_Channel_Select_2.
function popupmenu_Channel_Select_2_Callback(hObject, eventdata, handles)
% hObject    handle to popupmenu_Channel_Select_2 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hints: contents = cellstr(get(hObject,'String')) returns popupmenu_Channel_Select_2 contents as cell array
%        contents{get(hObject,'Value')} returns selected item from popupmenu_Channel_Select_2
set(handles.popupmenu_Recon_Select_2,'String',arrayfun(@(x)handles.params.ch_data{get(handles.popupmenu_Channel_Select_2,'Value'),1}.reviewer{x, 1}.recon_name, 1:length(handles.params.ch_data{get(handles.popupmenu_Channel_Select_2,'Value'), 1}.reviewer), 'UniformOutput',0));
set(handles.popupmenu_Recon_Select_2,'Value', 1.0);


% --- Executes during object creation, after setting all properties.
function popupmenu_Channel_Select_2_CreateFcn(hObject, eventdata, handles)
% hObject    handle to popupmenu_Channel_Select_2 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: popupmenu controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end


% --- Executes on selection change in popupmenu_Channel_Select_3.
function popupmenu_Channel_Select_3_Callback(hObject, eventdata, handles)
% hObject    handle to popupmenu_Channel_Select_3 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hints: contents = cellstr(get(hObject,'String')) returns popupmenu_Channel_Select_3 contents as cell array
%        contents{get(hObject,'Value')} returns selected item from popupmenu_Channel_Select_3
set(handles.popupmenu_Recon_Select_3,'String',arrayfun(@(x)handles.params.ch_data{get(handles.popupmenu_Channel_Select_3,'Value'),1}.reviewer{x, 1}.recon_name, 1:length(handles.params.ch_data{get(handles.popupmenu_Channel_Select_3,'Value'), 1}.reviewer), 'UniformOutput',0));
set(handles.popupmenu_Recon_Select_3,'Value', 1.0);


% --- Executes during object creation, after setting all properties.
function popupmenu_Channel_Select_3_CreateFcn(hObject, eventdata, handles)
% hObject    handle to popupmenu_Channel_Select_3 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: popupmenu controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end


% --- Executes on selection change in popupmenu_Recon_Select_1.
function popupmenu_Recon_Select_1_Callback(hObject, eventdata, handles)
% hObject    handle to popupmenu_Recon_Select_1 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hints: contents = cellstr(get(hObject,'String')) returns popupmenu_Recon_Select_1 contents as cell array
%        contents{get(hObject,'Value')} returns selected item from popupmenu_Recon_Select_1


% --- Executes during object creation, after setting all properties.
function popupmenu_Recon_Select_1_CreateFcn(hObject, eventdata, handles)
% hObject    handle to popupmenu_Recon_Select_1 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: popupmenu controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end


% --- Executes on selection change in popupmenu_Recon_Select_2.
function popupmenu_Recon_Select_2_Callback(hObject, eventdata, handles)
% hObject    handle to popupmenu_Recon_Select_2 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hints: contents = cellstr(get(hObject,'String')) returns popupmenu_Recon_Select_2 contents as cell array
%        contents{get(hObject,'Value')} returns selected item from popupmenu_Recon_Select_2


% --- Executes during object creation, after setting all properties.
function popupmenu_Recon_Select_2_CreateFcn(hObject, eventdata, handles)
% hObject    handle to popupmenu_Recon_Select_2 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: popupmenu controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end


% --- Executes on selection change in popupmenu_Recon_Select_3.
function popupmenu_Recon_Select_3_Callback(hObject, eventdata, handles)
% hObject    handle to popupmenu_Recon_Select_3 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hints: contents = cellstr(get(hObject,'String')) returns popupmenu_Recon_Select_3 contents as cell array
%        contents{get(hObject,'Value')} returns selected item from popupmenu_Recon_Select_3


% --- Executes during object creation, after setting all properties.
function popupmenu_Recon_Select_3_CreateFcn(hObject, eventdata, handles)
% hObject    handle to popupmenu_Recon_Select_3 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: popupmenu controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end


% --- Executes on selection change in popupmenu_Color_1.
function popupmenu_Color_1_Callback(hObject, eventdata, handles)
% hObject    handle to popupmenu_Color_1 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hints: contents = cellstr(get(hObject,'String')) returns popupmenu_Color_1 contents as cell array
%        contents{get(hObject,'Value')} returns selected item from popupmenu_Color_1


% --- Executes during object creation, after setting all properties.
function popupmenu_Color_1_CreateFcn(hObject, eventdata, handles)
% hObject    handle to popupmenu_Color_1 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: popupmenu controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end


% --- Executes on selection change in popupmenu_Color_2.
function popupmenu_Color_2_Callback(hObject, eventdata, handles)
% hObject    handle to popupmenu_Color_2 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hints: contents = cellstr(get(hObject,'String')) returns popupmenu_Color_2 contents as cell array
%        contents{get(hObject,'Value')} returns selected item from popupmenu_Color_2


% --- Executes during object creation, after setting all properties.
function popupmenu_Color_2_CreateFcn(hObject, eventdata, handles)
% hObject    handle to popupmenu_Color_2 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: popupmenu controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end


% --- Executes on selection change in popupmenu_Color_3.
function popupmenu_Color_3_Callback(hObject, eventdata, handles)
% hObject    handle to popupmenu_Color_3 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)

% Hints: contents = cellstr(get(hObject,'String')) returns popupmenu_Color_3 contents as cell array
%        contents{get(hObject,'Value')} returns selected item from popupmenu_Color_3

% FIXME: Please make it simpler.
str = get(handles.popupmenu_Color_3, 'String');
val = get(handles.popupmenu_Color_3, 'Value');
% Set current data to the selected data set.
switch str{val};
    case 'Green'
        set(handles.popupmenu_Channel_Select_3, 'Visible', 'on');
        set(handles.popupmenu_Recon_Select_3,   'Visible', 'on');
        
    case 'Red'
        set(handles.popupmenu_Channel_Select_3, 'Visible', 'on');
        set(handles.popupmenu_Recon_Select_3,   'Visible', 'on');
        
    case 'Blue'
        set(handles.popupmenu_Channel_Select_3, 'Visible', 'on');
        set(handles.popupmenu_Recon_Select_3,   'Visible', 'on');
        
    case 'Off'
        set(handles.popupmenu_Channel_Select_3, 'Visible','off');
        set(handles.popupmenu_Recon_Select_3,   'Visible','off');
        
end


% --- Executes during object creation, after setting all properties.
function popupmenu_Color_3_CreateFcn(hObject, eventdata, handles)
% hObject    handle to popupmenu_Color_3 (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    empty - handles not created until after all CreateFcns called

% Hint: popupmenu controls usually have a white background on Windows.
%       See ISPC and COMPUTER.
if ispc && isequal(get(hObject,'BackgroundColor'), get(0,'defaultUicontrolBackgroundColor'))
    set(hObject,'BackgroundColor','white');
end


% --- Executes on button press in pushbutton_Merge_View.
function pushbutton_Merge_View_Callback(hObject, eventdata, handles)
% hObject    handle to pushbutton_Merge_View (see GCBO)
% eventdata  reserved - to be defined in a future version of MATLAB
% handles    structure with handles and user data (see GUIDATA)
imageData = zeros(size(handles.params.ch_data{get(handles.popupmenu_Channel_Select_1,'Value'),1}.reviewer{get(handles.popupmenu_Recon_Select_1,'Value'), 1}.results.SupResIm, 1),size(handles.params.ch_data{get(handles.popupmenu_Channel_Select_1,'Value'),1}.reviewer{get(handles.popupmenu_Recon_Select_1,'Value'), 1}.results.SupResIm, 2),3);
imageData(:,:,get(handles.popupmenu_Color_1, 'Value')) = handles.params.ch_data{get(handles.popupmenu_Channel_Select_1,'Value'),1}.reviewer{get(handles.popupmenu_Recon_Select_1,'Value'), 1}.results.SupResIm;
imageData(:,:,get(handles.popupmenu_Color_2, 'Value')) = handles.params.ch_data{get(handles.popupmenu_Channel_Select_2,'Value'),1}.reviewer{get(handles.popupmenu_Recon_Select_2,'Value'), 1}.results.SupResIm;
if (get(handles.popupmenu_Color_3, 'Value') < 4)
    imageData(:,:,get(handles.popupmenu_Color_3, 'Value')) = handles.params.ch_data{get(handles.popupmenu_Channel_Select_3,'Value'),1}.reviewer{get(handles.popupmenu_Recon_Select_3,'Value'), 1}.results.SupResIm;
end
figure();
imagesc(double(imageData)/double(max(imageData(:)))); 
