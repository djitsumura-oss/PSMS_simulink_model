% Simulation Parameters
%clear; clc;

%内部モデルのパラメータ
% PMSM Parameters (IEEJ D1 Model: IPM)
% 電気学会D1モデル

Poles = 4;                % 極数
Pn    = Poles/2;  % 極対数 (2)
Ra_m    = 0.380;            % 巻線抵抗 [Ohm] (Ra)
Ld_m    = 11.2e-3;        % d軸インダクタンス [H]
Lq_m    = 19e-3;        % q軸インダクタンス [H]
Psi_m   = 0.107;           % 鎖交磁束 [Wb] (Psi)
J     = 0.001;           % 慣性モーメント [kg m^2]
D     = 0.0001;          % 粘性摩擦 [Nms/rad]

%プラントのパラメータ（★Simulink画面からの入力を優先、無い場合は誤差0）
if ~exist('Ra_error', 'var'), Ra_error=0; end
if ~exist('Ld_error', 'var'), Ld_error=0; end
if ~exist('Lq_error', 'var'), Lq_error=0; end
if ~exist('Psi_error', 'var'), Psi_error=0; end

Ra    = Ra_m+Ra_m*(Ra_error/100);            % 巻線抵抗 [Ohm] (Ra)
Ld    = Ld_m+Ld_m*(Ld_error/100);      % d軸インダクタンス [H]
Lq    = Lq_m+Lq_m*(Lq_error/100);        % q軸インダクタンス [H]
Psi   = Psi_m+Psi_m*(Psi_error/100);           % 鎖交磁束 [Wb] (Psi)


% Current Reference Calculation (Req:② Simple Torque Constant)
% 将来的にMTPA(Req:⑦)にするため、現在は簡易的な定数計算とする
% T = Pn * Psi * iq (id=0制御と仮定)
Kt = Pn * Psi; 

% Simulation Settings
Ts_sim = 1e-6; % シミュレーションステップ


% Controller Parameters (PI Gains)
% PI制御器
% 応答周波数 250rad/s 程度で極配置
if ~exist('wc', 'var'), wc = 250; end
Kp_d = Ld_m * wc;
Ki_d = Ra_m * wc;
Kp_q = Lq_m * wc;
Ki_q = Ra_m * wc;

%離散化パラメータ
F_sw = 4e3;             % スイッチング周波数 10kHz
Ts_ctrl = 1 / F_sw;      % 制御周期 [s] (100us)

% インバータparameter

Vdc = 282;              % 直流母線電圧 [V]
Td  = 2e-6;             % デッドタイム [s] (Req:⑪)
F_carrier = F_sw;       % PWMキャリア周波数 (4kHz)