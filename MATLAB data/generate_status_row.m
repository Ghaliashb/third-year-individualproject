function row = generate_status_row(lambda, mu, nHours)

row = ones(1,nHours);
state = 1;

for t = 1:nHours
    if state == 1
        if rand < lambda
            state = 0;
        end
    else
        if mu > 0 && rand < mu
            state = 1;
        end
    end
    row(t) = state;
end

end
