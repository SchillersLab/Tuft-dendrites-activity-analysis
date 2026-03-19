function C = clusteringCoefficient(G)
    % Check if G is a graph object or adjacency matrix
    if isa(G, 'graph')
        A = adjacency(G);  % If it's a graph object, convert to adjacency matrix
    else
        A = G;  % If it's already an adjacency matrix
    end
    
    % Initialize the clustering coefficients
    n = size(A, 1);  % number of nodes
    C = zeros(n, 1); % Vector for storing clustering coefficients
    
    % Calculate clustering coefficient for each node
    for i = 1:n
        neighbors = find(A(i, :));  % Find neighbors of node i
        k = length(neighbors);      % Degree of node i
        
        if k < 2
            C(i) = 0;  % If degree < 2, clustering coefficient is 0
        else
            % Count edges between neighbors
            neighborSubgraph = A(neighbors, neighbors); 
            C(i) = sum(neighborSubgraph(:)) / (k * (k - 1)); % Clustering coefficient formula
        end
    end
end
