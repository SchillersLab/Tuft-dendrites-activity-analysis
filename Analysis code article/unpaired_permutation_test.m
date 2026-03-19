function p = unpaired_permutation_test(x, y, varargin)
%UNPAIRED_PERMUTATION_TEST Two-sample permutation test (label shuffling).
%   p = unpaired_permutation_test(x, y) tests whether mean(x) - mean(y) = 0
%   using a permutation test that randomly reassigns pooled observations to
%   groups of sizes nx = numel(x) and ny = numel(y).
%
%   Name-Value pairs:
%     'Alternative'    - 'two-sided' (default) | 'greater' | 'less'
%                        greater tests mean(x)-mean(y) > 0; less tests < 0
%     'NPermutations'  - number of Monte Carlo permutations (default: 10000)
%     'ExactIfSmall'   - true/false; exact enumeration if C(N, nx) <= 1e6 (default: true)
%     'RandomState'    - scalar rng seed (default: [])
%     'DropNaN'        - true/false; drop NaNs before testing (default: true)
%
%   Example:
%     x = randn(30,1) + 0.3; y = randn(18,1);
%     p = unpaired_permutation_test(x,y,'Alternative','greater','NPermutations',5e4,'RandomState',1)

% ---- Parse inputs
ip = inputParser;
ip.addParameter('Alternative','two-sided',@(s)ischar(s)||isstring(s));
ip.addParameter('NPermutations',10000,@(z)isnumeric(z)&&isscalar(z)&&z>0);
ip.addParameter('ExactIfSmall',true,@(b)islogical(b)&&isscalar(b));
ip.addParameter('RandomState',[],@(z)isempty(z)||(isscalar(z)&&isnumeric(z)));
ip.addParameter('DropNaN',true,@(b)islogical(b)&&isscalar(b));
ip.parse(varargin{:});
alt   = lower(string(ip.Results.Alternative));
B     = ip.Results.NPermutations;
doExact = ip.Results.ExactIfSmall;
seed  = ip.Results.RandomState;
dropN = ip.Results.DropNaN;

% ---- Vectorize and handle NaNs
x = x(:); y = y(:);
if dropN
    x = x(isfinite(x)); 
    y = y(isfinite(y));
else
    if any(~isfinite(x)) || any(~isfinite(y))
        error('NaNs/Inf present. Set ''DropNaN'', true to drop missing values.');
    end
end
nx = numel(x); ny = numel(y);
if nx==0 || ny==0
    error('Both groups must contain at least one finite observation.');
end

% ---- Observed statistic
Tobs = mean(x) - mean(y);

% ---- Helper: count extremes per alternative
count_extreme = @(Tvals) switch_alt(Tvals, Tobs, alt);

% ---- Decide exact vs Monte Carlo
N = nx + ny;
comb_count = nchoosek_uint64(N, nx);  % may be huge; stored as uint64

if doExact && comb_count <= uint64(1e6)
    % Exact enumeration of all choose(N,nx) labelings
    pooled = [x; y];
    idx = 1:N;
    count = 0;
    % Iterate combinations of nx indices assigned to group X
    C = nchoosek(idx, nx);
    % Precompute complement mapping
    for r = 1:size(C,1)
        ix = C(r,:);
        iy = setdiff(idx, ix);
        Tx = mean(pooled(ix));
        Ty = mean(pooled(iy));
        T  = Tx - Ty;
        count = count + count_extreme(T);
    end
    p = double(count) / double(comb_count);
    return;
end

% ---- Monte Carlo label permutations
if ~isempty(seed)
    rng(seed);
end
pooled = [x; y];
N = numel(pooled);
idx = 1:N;
count = 0;
batch = min(100000, max(1, B));
remaining = B;
while remaining > 0
    k = min(batch, remaining);
    % Sample k random permutations of indices (subset selection without replacement)
    % Use random subset of size nx for group X each replicate
    % Generate k-by-nx matrix of unique indices per row
    % Method: random permutation per replicate (fast for moderate N)
    Tvals = zeros(k,1);
    for b = 1:k
        perm = randperm(N);
        ix = perm(1:nx);
        iy = perm(nx+1:end);
        Tx = mean(pooled(ix));
        Ty = mean(pooled(iy));
        Tvals(b) = Tx - Ty;
    end
    count = count + count_extreme(Tvals);
    remaining = remaining - k;
end

% Add-one smoothing to avoid zero p-values in MC mode
p = (count + 1) / (B + 1);
end

% ---- Tail handling
function k = switch_alt(Tvals, Tobs, alt)
    switch alt
        case "two-sided"
            k = sum(abs(Tvals) >= abs(Tobs));
        case "greater"
            k = sum(Tvals >= Tobs);
        case "less"
            k = sum(Tvals <= Tobs);
        otherwise
            error('Alternative must be ''two-sided'', ''greater'', or ''less''.');
    end
end

% ---- Combinations count in uint64
function c = nchoosek_uint64(n, k)
    k = min(k, n-k);
    if k<0 || k>n
        c = uint64(0); return;
    end
    num = uint64(1); den = uint64(1);
    for i = 1:k
        num = uint64(double(num) * (n - k + i));
        den = uint64(double(den) * i);
    end
    c = uint64(round(double(num)/double(den)));
end
