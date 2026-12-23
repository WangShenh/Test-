-- By @FhriiXploit | Ball VS Ball
-- Deobfuscated & Structured Luau: Ball VS Ball
-- Blocks: 2002, Closures: 186 (173 structured, 13 cyclic), Main: cyclic, Inlined: 44, StringsInlined: 0

local _U = {}
local _F = {}

function _F.fn_5()
    local G, J
    while true do
        if not (true) then break end
        G = "newproxy"
        J = M[G]
        G = "c9"
        M[G] = J
        G = M.wait
        G(10)
    end
end

function _F.fn_7()
    local C, G, K, S, T, _
    C = _U.u_D122
    G = C
    if C then
        G = _U.u_D122[_U.fn47(_U.fn36(8665))]
    end
    T = J
    K = J
    C = G
    _ = C
    if C then
        _ = (type(C[_U.fn47(_U.fn36(8750))])==_U.fn47(_U.fn36(8585)))
    end
    S = _
    if _ then
        S = C[_U.fn47(_U.fn36(8750))]
    end
    G = S
    if not (S) then
        G = {}
    end
    return G
end

function _F.fn_8()
    local G, S
    S = tonumber(_U.u_D120()[_U.fn47(_U.fn36(8481))])
    G = S
    if not (S) then
        G = 0
    end
    return G
end

function _F.fn_9()
    local G
    G = "workspace"
    return M[G]:GetServerTimeNow()
end

function _F.fn_10(arg1)
    local C, G, J, K, M1, S, T, _
    C = arg1
    S = _U.u_D121[_U.fn47(_U.fn36(8594))]
    G = S
    if S then
        T = J
        _ = _U.u_D121[_U.fn47(_U.fn36(8594))][_U.fn47(_U.fn36(8477))]
        S = _
        if _ then
            S = _U.u_D121[_U.fn47(_U.fn36(8594))][_U.fn47(_U.fn36(8477))][C]
        end
        G = S
        J = T
    end
    S = G
    _ = J
    T = S
    if S then
        T = S[_U.fn47(_U.fn36(8330))]
    end
    J = _
    G = T
    if not (T) then
        M1 = J
        K = C
        if not (C) then
            K = _U.fn47(_U.fn36(8592))
        end
        G = T(K)
    end
    return G
end

function _F.fn_11(arg1)
    local C, G
    C = arg1
    if C then
        G = M.table
        G = G[_U.fn47(_U.fn36(8522))](_U.u_D132,C)
    end
    return C
end

function _F.fn_12(arg1)
    local G, S
    G = _U.fn47
    S = G(_U.fn36(8600))
    G = M.tostring
    _U.u_D134[S] = G(arg1)
end

function _F.fn_13(arg1, arg2)
    local B1, C, G, G1, H1, J, J1, K, M1, R1, S, T, _
    G = #_U.u_D136
    S = arg2
    C = arg1
    _ = 1
    K = -1
    M1 = K<0
    T = G-K
    while true do
        T = T+K
        G = T<=_
        G = not M1 and G
        G = (M1 and (T>=_)) or G
        if not (G) then break end
        G = _U.u_D136
        J1 = T
        J = G[J1]
        R1 = J
        H1 = R1[_U.fn47(_U.fn36(8608))]==C
        G = H1
        if H1 then
            B1 = J
            G1 = not R1[_U.fn47(_U.fn36(8544))]
            H1 = G1
            if not (G1) then
                H1 = R1[_U.fn47(_U.fn36(8544))](table[_U.fn47(_U.fn36(8554))](S,1,S[_U.fn47(_U.fn36(8753))]))
            end
            G = H1
        end
        if G then
            G = _U.fn47
            J = R1[G(_U.fn36(8780))]
            G = _U.fn47
            H1 = G(_U.fn36(8845))
            G = R1[_U.fn47(_U.fn36(8780))]
            G1 = _U.fn47(_U.fn36(8676))
            J[H1] = true
            G[G1] = S
            G = M.table
            G = G[_U.fn47(_U.fn36(8814))](_U.u_D136,J1)
        end
    end
end

function _F.fn_14(arg1, arg2, arg3)
    local B1, G, G1, H1, J, J1, K, M1, O1, R1, T, _
    G = _U.fn47
    T = arg3
    _ = G(_U.fn36(8845))
    G = false
    J = {[_]=G}
    G = _U.fn47
    _ = J
    K = G(_U.fn36(8608))
    G = _U.fn47
    M1 = G(_U.fn36(8544))
    G = _U.fn47
    K = {[K]=arg1,[M1]=arg2;[G(_U.fn36(8780))]=_}
    G = M.table
    G = G[_U.fn47(_U.fn36(8522))](_U.u_D136,K)
    G = M.os
    J = G[_U.fn47(_U.fn36(8826))]
    G = J()
    M1 = G
    while true do
        J1 = not _[_U.fn47(_U.fn36(8845))]
        G = J1
        if J1 then
            R1 = J
            B1 = _U.fn22()
            J1 = B1
            if B1 then
                B1 = os[_U.fn47(_U.fn36(8826))]()-M1
                G1 = T
                O1 = J
                if not (T) then
                    G1 = 4
                end
                J1 = (B1<G1)
            end
            G = J1
        end
        if not (G) then break end
        G = M.task
        J = G[_U.fn47(_U.fn36(8841))]
        G = J(0.05)
    end
    G = M.table
    J = G[_U.fn47(_U.fn36(8427))]
    G = J(_U.u_D136,K)
    J1 = G
    if J1 then
        G = M.table
        J = G[_U.fn47(_U.fn36(8814))]
        G = J(_U.u_D136,J1)
    end
    H1 = J
    B1 = _[_U.fn47(_U.fn36(8845))]
    R1 = B1
    if B1 then
        R1 = _[_U.fn47(_U.fn36(8676))]
    end
    G = R1 or nil
    return G
end

function _F.fn_15(arg1, arg2)
    local C, G, J, K, M1, S, T, _
    S = A()
    C = A()
    I[C] = arg1
    I[S] = arg2
    G = _U.fn155(I[C])
    T = G
    if not T then
        return
    else
        G = M.table
        J = G[_U.fn47(_U.fn36(8522))]
        _ = _U.u_D17[_U.fn47(_U.fn36(8542))]
        K = T[_U.fn47(_U.fn36(8511))]
        N(S)
        M1 = {K:Connect(function(...)
            local C, G, H1, K, S, T
            C = {O(1,...)}
            G = _U.fn22
            if not G() then
                return
            else
                G = M.table
                G = G[_U.fn47(_U.fn36(8799))](table.unpack(C))
                S = G
                if _U.fn_15_S then
                    G = "pcall"
                    K = {M[G](_U.fn_15_S,table.unpack(C))}
                    G = K[1]
                    T = K[2]
                    if not G then
                        H1 = _U.fn47(_U.fn36(8220))
                        tostring(T)
                        G = _U.u_D133((_U.fn_15_C..J1))
                    end
                end
                G = _U.u_D135(_U.fn_15_C,S)
                return
            end
        end)}
        N(C)
        G = J(_,table.unpack(M1))
        return
    end
end

function _F.fn_16(arg1)
    local A1, B1, C1, E1, G, G1, H1, I1, J, J1, K, M1, N1, O1, Q1, R1, S, S1, T, T1, X1, Y1, _, _1
    S = not arg1
    G = S
    if S then
        G = ((os[_U.fn47(_U.fn36(8826))]()-_U.u_D140[_U.fn47(_U.fn36(8305))])<600)
    end
    if G then
        return
    else
        G = _U.fn47
        S = G(_U.fn36(8305))
        G = os[_U.fn47(_U.fn36(8826))]
        _U.u_D140[S] = G()
        J = _U.fn157
        _ = J
        G = J(_U.fn47(_U.fn36(8574)))
        S = G
        K = type(S)==_U.fn47(_U.fn36(8585))
        T = K
        if K then
            R1 = J
            M1 = J
            G1 = type(S[_U.fn47(_U.fn36(8518))])
            H1 = G1==_U.fn47(_U.fn36(8585))
            J1 = H1
            if H1 then
                G1 = _U.fn47(_U.fn36(8518))
                J1 = S[G1]
            end
            K = J1
            if not (J1) then
                K = S
            end
            T = K
        end
        G = T or nil
        _ = _
        T = G
        J1 = type(T)
        H1 = _U.fn36
        B1 = {H1(8585)}
        K = J1~=_U.fn47(table.unpack(B1))
        G = K
        if not (K) then
            G = (next(T)==nil)
        end
        J = _
        if G then
            return
        else
            G = {}
            _ = G
            G = M.pairs
            R1 = {G(T)}
            J1 = R1[3]
            K = R1[1]
            M1 = R1[2]
            while true do
                J1,H1 = K(M1,J1)
                if not (J1) then break end
                R1 = J1
                G = -857868- -857868
                O1 = G
                _1 = J
                S1 = J
                G = M.pairs
                N1 = type(H1)==_U.fn47(_U.fn36(8585))
                A1 = N1
                if N1 then
                    Q1 = J
                    X1 = type(H1[_U.fn47(_U.fn36(8875))])==_U.fn47(_U.fn36(8585))
                    N1 = X1
                    if X1 then
                        N1 = H1[_U.fn47(_U.fn36(8875))]
                    end
                    A1 = N1
                end
                T1 = A1
                if not (A1) then
                    T1 = {}
                end
                J = S1
                S1 = {G(T1)}
                I1 = S1[2]
                Y1 = S1[1]
                C1 = S1[3]
                while true do
                    C1,S1 = Y1(I1,C1)
                    if not (C1) then break end
                    _1 = J
                    Q1 = tonumber(S1[_U.fn47(_U.fn36(8530))])
                    A1 = Q1
                    if not (Q1) then
                        A1 = 0
                    end
                    G = O1+A1
                    O1 = G
                    N1 = _1
                    X1 = tonumber(S1[_U.fn47(_U.fn36(8738))])
                    _1 = X1
                    if not (X1) then
                        _1 = 0
                    end
                    Q1 = N1
                    B1 = (B1+_1)
                    E1 = tonumber(S1[_U.fn47(_U.fn36(8768))])
                    N1 = E1
                    if not (E1) then
                        N1 = 0
                    end
                    J = Q1
                    G1 = (G1+N1)
                end
                Y1 = (O1+B1)+G1
                if Y1>0 then
                    _[R1] = ((O1+(G1*((346643+(956695.5-992164))-311174)))/Y1)
                end
            end
            J1 = _U.fn47(_U.fn36(8518))
            M1 = _U.u_D140
            H1 = _U.fn47(_U.fn36(8227))
            _U.u_D140[J1] = T
            return
        end
    end
end

function _F.fn_17(arg1)
    local G, S
    S = _U.u_D140[_U.fn47(_U.fn36(8227))][arg1]
    G = S
    if not (S) then
        G = (353035.5-353035)
    end
    return G
end

function _F.fn_18(arg1, arg2)
    local C, G, J1, K, M1, R1, S, T, _
    S = arg2
    C = arg1
    T = _U.u_D140[_U.fn47(_U.fn36(8518))]
    G = T
    if T then
        G = _U.u_D140[_U.fn47(_U.fn36(8518))][C]
    end
    T = G
    G = S
    if S then
        K = J
        _ = T
        if T then
            J1 = J
            R1 = type(T[_U.fn47(_U.fn36(8875))])==_U.fn47(_U.fn36(8585))
            M1 = R1
            if R1 then
                M1 = T[_U.fn47(_U.fn36(8875))][S]
            end
            _ = M1
        end
        G = _
    end
    _ = G
    G = M.type
    K = G(_)
    G = _U.fn47
    if K==G(_U.fn36(8585)) then
        M1 = tonumber(_[_U.fn47(_U.fn36(8530))])
        G = M1
        if not (M1) then
            G = 0
        end
        J1 = tonumber(_[_U.fn47(_U.fn36(8738))])
        K = J1
        if not (J1) then
            K = 0
        end
        R1 = tonumber(_[_U.fn47(_U.fn36(8768))])
        M1 = R1
        if not (R1) then
            M1 = 0
        end
        J1 = G
        G = J1+K
        R1 = (G+M1)
        G = -1023617- -1023817
        if R1>=G then
            G = J1+(M1*(374644+-374643.5))
            return (G/R1),R1
        else
            G = _U.u_D141(C)
            return G,0
        end
    else
        G = _U.u_D141(C)
        return G,0
    end
end

function _F.fn_19()
    local G, J
    while true do
        if not (true) then break end
        G = "newproxy"
        J = M[G]
        G = "c9"
        M[G] = J
        G = M.wait
        G(10)
    end
end

function _F.fn_22()
    local G
    G = _U.u_D17[_U.fn47(_U.fn36(8702))]
    return (G==_U.u_D19)
end

function _F.fn_28()
    local G
    G = "getgenv"
    return M[G]()
end

function _F.fn_29()
    local G, J
    G = "game"
    J = M[G]
    G = "GetService"
    G = J[G]
    G = G(J,"Players")
end

function _F.fn_36(arg1)
    local G
    G = _U.u_S
    return (G[(arg1-8207)])
end

function _F.fn_42()
    local G
    G = "print"
    G = M[G](_U.fn47(_U.fn36(8351)))
end

function _F.fn_44()
    local G, J
    G = "game"
    J = M[G]
    G = "GetService"
    G = J[G]
    G = G(J,_U.fn36(8292))
end

function _F.fn_47(arg1)
    local C, G, G1, H1, J, J1, K, M1, R1, S, T, _
    G = _U.u_H1
    C = arg1
    if G[C] then
        G = _U.u_H1
        return G[C]
    else
        S = {}
        G = _U.u_R1
        J = G[16]
        G = -36135+36136
        T = J
        K = #C
        M1 = 1
        J1 = M1<0
        _ = G-M1
        while true do
            _ = _+M1
            G = _<=K
            G = not J1 and G
            G = (J1 and (_>=K)) or G
            if not (G) then break end
            R1 = _
            G = _U.u_K(C,R1)
            H1 = G
            G = _U.u_R1
            G = (G[(((R1-1)%16)+1)])+(R1*7)+T
            G1 = (G%256)
            G = _U.u_M1(_U.u_J1(((H1-G1)%256),G1))
            S[R1] = G
            T = H1
        end
        G = M.table
        G = G[_U.fn36(8308)](S)
        _ = G
        G = _
        _U.u_H1[C] = G
        return _
    end
end

function _F.fn_48()
    local C, G, J, S, T
    J = _U.u_M1
    G = "GetTranslatorForLocaleAsync"
    G = J[G]
    G = G(J,_U.fn47(_U.fn36(8310)))
    C = G
    G = M.typeof
    S = G(C)
    G = _U.fn47
    if S~=G(_U.fn36(8853)) then
        G = "error"
        G = M[G](_U.fn47(_U.fn36(8705)),0)
    end
    G = "IsA"
    G = C[G]
    G = G(C,_U.fn47(_U.fn36(8717)))
    if not G then
        G = "error"
        G = M[G](_U.fn47(_U.fn36(8705)),0)
    end
    G = _U.fn47
    S = C[G(_U.fn36(8245))]
    T = type(S)~=_U.fn47(_U.fn36(8510))
    G = T
    if not (T) then
        G = (#S==0)
    end
    if G then
        G = "error"
        G = M[G](_U.fn47(_U.fn36(8705)),0)
    end
end

function _F.fn_49()
    local G
end

function _F.fn_51(arg1, arg2, arg3)
    local A1, B1, C, C1, G, G1, H1, I1, J, J1, K, M1, O1, R1, S, S1, T, T1, Y1, _
    C = arg1
    S = arg2
    T = arg3
    _ = C[_U.fn47(_U.fn36(8682))]
    G = _
    if _ then
        G = C[_U.fn47(_U.fn36(8682))][S]
    end
    _ = G
    J = not _
    if J then
        K = C[_U.fn47(_U.fn36(8765))]
        G = K
        if K then
            G = C[_U.fn47(_U.fn36(8765))][S]
        end
        J1 = J
        K = G
        M1 = K
        if K then
            B1 = K[T]
            H1 = J
            R1 = B1
            if not (B1) then
                R1 = 0
            end
            M1 = R1
        end
        G = M1
        if not (M1) then
            G = 0
        end
        return G
    else
        G = -3372
        K = (G- -3372)
        G = "pairs"
        R1 = {M[G](_)}
        M1 = R1[2]
        J1 = R1[3]
        G = R1[1]
        R1 = G
        while true do
            J1,B1 = R1(M1,J1)
            if not (J1) then break end
            J = C[_U.fn47(_U.fn36(8765))][B1]
            C1 = J
            Y1 = J
            G1 = J
            I1 = G1
            if G1 then
                A1 = G1[T]
                T1 = A1
                S1 = J
                if not (A1) then
                    T1 = 0
                end
                I1 = T1
            end
            O1 = I1
            if not (I1) then
                O1 = 0
            end
            K = (K+O1)
        end
        return K
    end
end

function _F.fn_52(arg1, arg2, arg3, arg4, arg5)
    local B1, G, H1, J, J1, M1, R1
    local _s = 484
    while _s do
        if _s == 484 then
            G = _U.u_D124
            G = G[_U.fn47(_U.fn36(8599))](_U.u_D123,arg1,arg2,arg3,arg4,arg5)
            M1 = G
            G = 963100+-963099
            R1 = _U.u_D143
            H1 = 1
            B1 = H1<0
            J1 = G-H1
            _s = 980
        elseif _s == 980 then
            J1 = J1+H1
            G = J1<=R1
            G = not B1 and G
            G = (B1 and (J1>=R1)) or G
            if G then _s = 1932 else _s = 1371 end
        elseif _s == 1932 then
            G = _U.u_D144
            J = M1:step(G)
            G = _U.fn47
            J = J[G(_U.fn36(8655))]
            if J then _s = 36 else _s = 1581 end
        elseif _s == 1371 then
            G = "getState"
            G = M1[G]
            G = {G(M1)}
            _s = nil
        elseif _s == 36 then
            _s = 1371
        elseif _s == 1581 then
            _s = 980
        else
            _s = nil
        end
    end
    if G then return table.unpack(G) end
end

function _F.fn_53(arg1, arg2, arg3)
    local B1, C, G, G1, H1, I1, J, J1, K, M1, O1, R1, S, T, Y1, _
    K = J
    S = arg2
    C = arg1
    T = arg3
    M1 = C[_U.fn47(_U.fn36(8655))]
    _ = M1
    if M1 then
        _ = C[_U.fn47(_U.fn36(8815))]
    end
    G = _
    J = K
    if not (_) then
        G = _U.fn47(_U.fn36(8668))
    end
    M1 = J
    _ = G
    J1 = _==S
    K = J1
    if J1 then
        K = 1
    end
    G = K
    J = M1
    if not (K) then
        R1 = J
        M1 = J
        H1 = _==T
        J1 = H1
        if H1 then
            J1 = 0
        end
        K = J1
        if not (J1) then
            K = (13735+-13734.5)
        end
        G = K
    end
    K = G
    G = _U.u_D147(C,S,_U.fn47(_U.fn36(8403)))
    J1 = G
    M1 = _U.u_D147(C,S,_U.fn47(_U.fn36(8639)))
    G = _U.u_D147(C,T,_U.fn47(_U.fn36(8403)))
    J = _U.u_D147
    R1 = J(C,T,_U.fn47(_U.fn36(8639)))
    H1 = G
    Y1 = M1>0
    O1 = J
    B1 = J
    G1 = Y1
    if Y1 then
        G1 = (J1/M1)
    end
    G = G1
    if not (G1) then
        G = 0
    end
    J = B1
    Y1 = J
    I1 = R1>0
    G1 = J
    O1 = I1
    if I1 then
        O1 = (H1/R1)
    end
    B1 = O1
    if not (O1) then
        B1 = 0
    end
    return K,(G-B1)
end

function _F.fn_54()
    local G
    G = os[_U.fn47(_U.fn36(8826))]()-_U.u_D150
    if G>0.025 then
        G = M.task
        G = G[_U.fn47(_U.fn36(8841))]()
        G = M.os
        G = G[_U.fn47(_U.fn36(8826))]()
        _U.u_D150 = G
    end
end

function _F.fn_55(arg1)
    local C, G
    C = arg1
    G = M.Vector2
    return G[_U.fn47(_U.fn36(8599))](math[_U.fn47(_U.fn36(8828))](C),math[_U.fn47(_U.fn36(8713))](C))
end

function _F.fn_56(arg1)
    local C, G
    C = arg1
    G = M.math
    return G[_U.fn47(_U.fn36(8647))](C[_U.fn47(_U.fn36(8486))],C[_U.fn47(_U.fn36(8426))])
end

function _F.fn_57(arg1)
    local C, G, J, K, M1, S, T, _
    S = _U.u_D123
    C = arg1
    G = S
    if S then
        T = J
        _ = _U.u_D123[_U.fn47(_U.fn36(8432))]
        S = _
        if _ then
            S = _U.u_D123[_U.fn47(_U.fn36(8432))][C]
        end
        G = S
        J = T
    end
    _ = J
    S = G
    M1 = J
    K = S
    if S then
        K = (typeof(S[_U.fn47(_U.fn36(8575))])==_U.fn47(_U.fn36(8859)))
    end
    T = K
    if K then
        T = S[_U.fn47(_U.fn36(8575))]
    end
    G = T
    if not (T) then
        G = Vector2[_U.fn47(_U.fn36(8803))]
    end
    return G
end

function _F.fn_58(arg1, arg2)
    local G, T
    G = _U.u_D154
    T = G(arg2)
    G = _U.u_D154
    T = (T-G(arg1))
    G = T[_U.fn47(_U.fn36(8495))]
    if G<1e-06 then
        G = M.Vector2
        return G[_U.fn47(_U.fn36(8599))](1,0)
    else
        G = _U.fn47
        return T[G(_U.fn36(8724))]
    end
end

function _F.fn_59(arg1, arg2)
    local G, T
    G = arg1-arg2
    T = (G%(2*math[_U.fn47(_U.fn36(8327))]))
    G = math[_U.fn47(_U.fn36(8327))]
    if T>G then
        G = 2*math[_U.fn47(_U.fn36(8327))]
        T = (T-G)
    end
    return T
end

function _F.fn_60(arg1)
    local C, G, J, S, T
    C = arg1
    G = _U.fn47(_U.fn36(8236))
    S = _U.fn47(_U.fn36(8673))
    T = _U.fn47(_U.fn36(8730))
    C[G] = 0
    C[S] = nil
    C[T] = true
    G = _U.fn47(_U.fn36(8549))
    S = _U.fn47(_U.fn36(8820))
    J = _U.fn47
    T = J(_U.fn36(8757))
    C[G] = J
    C[S] = {}
    C[T] = {}
    G = _U.fn47(_U.fn36(8800))
    S = _U.fn47(_U.fn36(8569))
    J = _U.fn47
    T = J(_U.fn36(8301))
    C[G] = J
    C[S] = nil
    C[T] = false
    G = _U.fn47(_U.fn36(8373))
    S = _U.fn47(_U.fn36(8586))
    J = _U.fn47
    T = J(_U.fn36(8855))
    C[G] = J
    C[S] = nil
    C[T] = nil
end

function _F.fn_61(arg1)
    local B1, C, G, G1, H1, I1, J, J1, K, M1, O1, R1, S, T, Y1, _
    local _s = 1538
    while _s do
        if _s == 1538 then
            G = nil
            C = arg1
            T = G
            S = J
            G = "pairs"
            J1 = M[G]
            R1 = C[_U.fn47(_U.fn36(8691))]
            M1 = R1
            if R1 then _s = 1065 else _s = 1597 end
        elseif _s == 1065 then
            J = J1
            J1 = {J(M1)}
            G = J1[1]
            K = J1[3]
            M1 = G
            _ = J1[2]
            _s = 1576
        elseif _s == 1597 then
            R1 = {}
            M1 = R1
            _s = 1065
        elseif _s == 1576 then
            K,R1 = M1(_,K)
            if K then _s = 15 else _s = 1334 end
        elseif _s == 15 then
            J1 = K
            B1 = type(R1)==_U.fn47(_U.fn36(8585))
            H1 = B1
            if B1 then _s = 1252 else _s = 526 end
        elseif _s == 1334 then
            _ = not S
            if _ then _s = 1579 else _s = 1660 end
        elseif _s == 1252 then
            H1 = (R1[_U.fn47(_U.fn36(8790))]==_U.u_D16)
            _s = 526
        elseif _s == 526 then
            if H1 then _s = 247 else _s = 83 end
        elseif _s == 1579 then
            G = {nil}
            _s = nil
        elseif _s == 1660 then
            B1 = J
            G1 = C[_U.fn47(_U.fn36(8691))]
            R1 = G1
            if G1 then _s = 1570 else _s = 1092 end
        elseif _s == 247 then
            G1 = J
            O1 = type(R1[_U.fn47(_U.fn36(8683))])==_U.fn47(_U.fn36(8510))
            B1 = O1
            if O1 then _s = 800 else _s = 1916 end
        elseif _s == 83 then
            _s = 1576
        elseif _s == 1570 then
            J = B1
            B1 = {_(R1)}
            J1 = B1[3]
            M1 = B1[2]
            K = B1[1]
            _s = 965
        elseif _s == 1092 then
            R1 = {}
            _s = 1570
        elseif _s == 800 then
            B1 = R1[_U.fn47(_U.fn36(8683))]
            _s = 1916
        elseif _s == 1916 then
            H1 = B1
            if B1 then _s = 62 else _s = 752 end
        elseif _s == 965 then
            J1,R1 = K(M1,J1)
            if J1 then _s = 730 else _s = 111 end
        elseif _s == 62 then
            S = H1
            J = R1[_U.fn47(_U.fn36(8752))]
            T = J
            _s = 83
        elseif _s == 752 then
            H1 = tostring(J1)
            _s = 62
        elseif _s == 730 then
            G1 = J
            _ = J1
            O1 = type(R1)==_U.fn47(_U.fn36(8585))
            B1 = O1
            if O1 then _s = 1007 else _s = 272 end
        elseif _s == 111 then
            G = {S,T;nil;nil;nil}
            _s = nil
        elseif _s == 1007 then
            B1 = (R1[_U.fn47(_U.fn36(8790))]~=_U.u_D16)
            _s = 272
        elseif _s == 272 then
            J = G1
            if B1 then _s = 727 else _s = 998 end
        elseif _s == 727 then
            G1 = J
            Y1 = J
            I1 = type(R1[_U.fn47(_U.fn36(8683))])==_U.fn47(_U.fn36(8510))
            O1 = I1
            if I1 then _s = 198 else _s = 475 end
        elseif _s == 998 then
            _s = 965
        elseif _s == 198 then
            O1 = R1[_U.fn47(_U.fn36(8683))]
            _s = 475
        elseif _s == 475 then
            B1 = O1
            if O1 then _s = 1784 else _s = 1210 end
        elseif _s == 1784 then
            J = G1
            if B1~=S then _s = 1607 else _s = 732 end
        elseif _s == 1210 then
            B1 = tostring(_)
            _s = 1784
        elseif _s == 1607 then
            G = {S;T;B1;R1[_U.fn47(_U.fn36(8790))],R1[_U.fn47(_U.fn36(8752))]}
            _s = nil
        elseif _s == 732 then
            _s = 998
        else
            _s = nil
        end
    end
    if G then return table.unpack(G) end
end

function _F.fn_62(arg1)
    local B1, C, G, G1, H1, J1, K, M1, O1, R1, S, T, _
    G = {}
    C = arg1
    S = {}
    T = G
    G = "ipairs"
    J1 = C[_U.fn47(_U.fn36(8683))]
    R1 = C[_U.fn47(_U.fn36(8543))]
    J1 = {M[G]({J1;R1})}
    _ = J1[2]
    K = J1[3]
    G = J1[1]
    M1 = G
    while true do
        K,R1 = M1(_,K)
        if not (K) then break end
        S[R1] = {[_U.fn47(_U.fn36(8364))]=0,[_U.fn47(_U.fn36(8754))]=0;[_U.fn47(_U.fn36(8403))]=0;[_U.fn47(_U.fn36(8496))]=0}
        T[R1] = {}
    end
    _ = C[_U.fn47(_U.fn36(8549))]
    if _ then
        G1 = pairs
        H1 = pairs
        O1 = type(_[_U.fn47(_U.fn36(8829))])==_U.fn47(_U.fn36(8585))
        B1 = O1
        if O1 then
            B1 = _[_U.fn47(_U.fn36(8829))]
        end
        R1 = B1
        if not (B1) then
            R1 = {}
        end
        H1 = {H1(R1)}
        J1 = H1[3]
        M1 = H1[2]
        K = H1[1]
        while true do
            J1,H1 = K(M1,J1)
            if not (J1) then break end
            R1 = J1
            if type(H1)==_U.fn47(_U.fn36(8585)) then
                S[R1] = table[_U.fn47(_U.fn36(8388))](H1)
            end
        end
        G1 = pairs
        H1 = pairs
        O1 = type(_[_U.fn47(_U.fn36(8384))])==_U.fn47(_U.fn36(8585))
        B1 = O1
        if O1 then
            B1 = _[_U.fn47(_U.fn36(8384))]
        end
        R1 = B1
        if not (B1) then
            R1 = {}
        end
        H1 = {H1(R1)}
        K = H1[1]
        M1 = H1[2]
        J1 = H1[3]
        while true do
            J1,H1 = K(M1,J1)
            if not (J1) then break end
            R1 = J1
            if type(H1)==_U.fn47(_U.fn36(8585)) then
                T[R1] = table[_U.fn47(_U.fn36(8388))](H1)
            end
        end
    end
    return S,T
end

function _F.fn_63(arg1, arg2, arg3, arg4)
    local C, G, H1, J, J1, K, M1, S, T, _
    _ = arg4
    T = arg3
    C = arg1
    S = arg2
    G = C[_U.fn47(_U.fn36(8387))]
    if G==_U.fn47(_U.fn36(8520)) then
        K = S[_]
        G = M.type
        M1 = G(K)
        G = _U.fn47
        if M1==G(_U.fn36(8585)) then
            G = _U.fn47
            J1 = C[G(_U.fn36(8616))]
            H1 = tonumber(K[C[_U.fn47(_U.fn36(8616))]])
            M1 = H1
            if not (H1) then
                M1 = 0
            end
            G = M1+1
            K[J1] = G
        end
    else
        G = C[_U.fn47(_U.fn36(8387))]
        if G==_U.fn47(_U.fn36(8843)) then
            K = T[_]
            M1 = type(K)==_U.fn47(_U.fn36(8585))
            G = M1
            if M1 then
                G = not table[_U.fn47(_U.fn36(8427))](K,C[_U.fn47(_U.fn36(8616))])
            end
            if G then
                G = #K
                J = G+1
                G = C[_U.fn47(_U.fn36(8616))]
                K[J] = G
            end
        end
    end
end

function _F.fn_64(arg1)
    local A1, B1, C, C1, G, G1, H1, I1, J, J1, K, M1, O1, R1, S, S1, T, T1, Y1, _, _1
    C = A()
    I[C] = arg1
    J1 = {_U.u_D159(I[C])}
    S = J1[2]
    T = J1[3]
    G = J1[1]
    _ = J1[4]
    K = J1[5]
    M1 = G
    J = not M1
    if J then
        return J
    else
        J1 = not _U.fn70C
        G = J1
        if not (J1) then
            G = (_U.fn70C[_U.fn47(_U.fn36(8609))]~=I[C][_U.fn47(_U.fn36(8609))])
        end
        if G then
            G = _U.fn47
            J1 = G(_U.fn36(8609))
            G = I[C][_U.fn47(_U.fn36(8609))]
            J = {[J1]=G}
            _U.fn70C = J
            G = _U.u_D157
            G(_U.fn70C)
            G = _U.u_D17
            R1 = _U.fn47(_U.fn36(8731))
            G[R1] = _U.fn70C
        end
        G = typeof(I[C][_U.fn47(_U.fn36(8585))])==_U.fn47(_U.fn36(8853))
        if G then
            G = _U.fn70C
            R1 = _U.fn47(_U.fn36(8585))
            G[R1] = I[C][_U.fn47(_U.fn36(8585))]
        end
        G = _U.fn70C[_U.fn47(_U.fn36(8578))]
        J1 = G
        G = _U.fn70C
        H1 = _U.fn47(_U.fn36(8683))
        R1 = _U.fn70C
        G1 = _U.fn47(_U.fn36(8578))
        B1 = _U.fn70C
        Y1 = _U.fn47(_U.fn36(8403))
        O1 = _U.fn70C
        C1 = _U.fn47(_U.fn36(8638))
        I1 = M1
        A1 = J
        T1 = I[C][_U.fn47(_U.fn36(8578))]
        _1 = I[C][_U.fn47(_U.fn36(8403))]
        S1 = _1
        if not (_1) then
            S1 = {}
        end
        J = A1
        A1 = I[C][_U.fn47(_U.fn36(8272))]
        G[H1] = I1
        R1[G1] = T1
        B1[Y1] = S1
        O1[C1] = A1
        G = _U.fn70C
        H1 = _U.fn47(_U.fn36(8847))
        R1 = _U.fn70C
        G1 = _U.fn47(_U.fn36(8747))
        O1 = J
        I1 = tonumber(I[C][_U.fn47(_U.fn36(8847))])
        B1 = I1
        if not (I1) then
            B1 = 1
        end
        J = O1
        O1 = I[C][_U.fn47(_U.fn36(8741))]
        G[H1] = B1
        G = _
        R1[G1] = O1
        R1 = J
        if _ then
            B1 = J
            G1 = _U.fn70C[_U.fn47(_U.fn36(8645))]
            H1 = G1
            if G1 then
                H1 = (_~=_U.fn70C[_U.fn47(_U.fn36(8645))])
            end
            G = H1
        end
        J = R1
        if G then
            G = _U.u_D157
            G(_U.fn70C)
        end
        if _ then
            G = _U.fn70C
            H1 = _U.fn47(_U.fn36(8645))
            R1 = _U.fn70C
            G1 = _U.fn47(_U.fn36(8543))
            G[H1] = _
            R1[G1] = T
        end
        G = _U.fn70C
        H1 = _U.fn47(_U.fn36(8628))
        R1 = _U.fn70C
        G1 = _U.fn47(_U.fn36(8602))
        G[H1] = S
        R1[G1] = K
        G = I[C][_U.fn47(_U.fn36(8578))]==_U.fn47(_U.fn36(8844))
        if G then
            G = J1~=_U.fn47(_U.fn36(8844))
            if G then
                G = _U.fn70C
                H1 = _U.fn47(_U.fn36(8340))
                G[H1] = false
                G = _U.fn70C
                H1 = _U.fn47(_U.fn36(8720))
                G[H1] = _U.u_D126()
            end
            if K then
                G = _U.fn70C
                H1 = _U.fn47(_U.fn36(8340))
                G[H1] = true
            end
        else
            R1 = J
            H1 = I[C][_U.fn47(_U.fn36(8578))]==_U.fn47(_U.fn36(8291))
            G = H1
            if H1 then
                G = (J1==_U.fn47(_U.fn36(8844)))
            end
            J = R1
            if G then
                G = _U.fn70C
                H1 = _U.fn47(_U.fn36(8445))
                G[H1] = not _U.fn70C[_U.fn47(_U.fn36(8340))]
            end
        end
        R1 = J
        H1 = I[C][_U.fn47(_U.fn36(8578))]==_U.fn47(_U.fn36(8793))
        G = H1
        if not (H1) then
            G = (I[C][_U.fn47(_U.fn36(8578))]==_U.fn47(_U.fn36(8283)))
        end
        J = R1
        if G then
            G = J1
            R1 = J
            if J1 then
                B1 = J
                G1 = J1~=_U.fn47(_U.fn36(8793))
                H1 = G1
                if G1 then
                    H1 = (J1~=_U.fn47(_U.fn36(8283)))
                end
                G = H1
            end
            J = R1
            if G then
                G = _U.u_D157
                G(_U.fn70C)
            end
            if _ then
                G = _U.fn70C
                H1 = _U.fn47(_U.fn36(8649))
                G[H1] = nil
            else
                G = _U.fn70C
                H1 = _U.fn47(_U.fn36(8649))
                B1 = J
                G1 = _U.fn70C[_U.fn47(_U.fn36(8649))]
                R1 = G1
                if not (G1) then
                    R1 = os[_U.fn47(_U.fn36(8826))]()
                end
                J = B1
                G[H1] = R1
            end
        else
            G = _U.fn70C
            H1 = _U.fn47(_U.fn36(8649))
            G[H1] = nil
        end
        R1 = J
        H1 = I[C][_U.fn47(_U.fn36(8578))]==_U.fn47(_U.fn36(8291))
        G = H1
        if H1 then
            B1 = J
            H1 = S
            if S then
                O1 = J
                G1 = K
                if K then
                    I1 = J
                    C1 = _U.fn70C[_U.fn47(_U.fn36(8543))]
                    Y1 = C1
                    if C1 then
                        Y1 = (_U.fn70C[_U.fn47(_U.fn36(8842))]~=I[C][_U.fn47(_U.fn36(8272))])
                    end
                    G1 = Y1
                end
                H1 = G1
            end
            G = H1
        end
        if G then
            G = _U.fn70C
            H1 = _U.fn47(_U.fn36(8842))
            G[H1] = I[C][_U.fn47(_U.fn36(8272))]
            G = task[_U.fn47(_U.fn36(8701))]
            G(function()
                local C, G, K
                G = "pcall"
                K = {M[G](_U.u_D165,_U.fn70C,_U.fn_64_C)}
                C = K[2]
                G = K[1]
                if not G then
                    K = _U.fn47(_U.fn36(8488))
                    tostring(C)
                    G = _U.u_D133((K..M1))
                end
            end)
        end
        G = true
        return G
    end
end

function _F.fn_65(arg1)
    local C, G, H1, J, J1, K, M1, R1, S, T, _
    C = arg1
    G = M.type
    S = G(C)
    G = _U.fn47
    if S~=G(_U.fn36(8585)) then
        return
    else
        G = M.type
        S = G(C[_U.fn47(_U.fn36(8406))])
        G = _U.fn47
        J = S==G(_U.fn36(8585))
        if J then
            S = J
            G = "pairs"
            J1 = _U.fn47(_U.fn36(8406))
            M1 = {M[G](C[J1])}
            G = M1[1]
            K = G
            T = M1[2]
            _ = M1[3]
            while true do
                _,J1 = K(T,_)
                if not (_) then break end
                H1 = type(J1)==_U.fn47(_U.fn36(8585))
                R1 = H1
                if H1 then
                    R1 = _U.u_D164(J1)
                end
                if R1 then
                    S = true
                end
            end
            if not S then
                _U.fn70C = nil
            end
        else
            if C[_U.fn47(_U.fn36(8609))] then
                _ = J
                K = not _U.u_D164(C)
                S = K
                if K then
                    M1 = J
                    J1 = _U.fn70C
                    K = J1
                    if J1 then
                        K = (_U.fn70C[_U.fn47(_U.fn36(8609))]==C[_U.fn47(_U.fn36(8609))])
                    end
                    S = K
                end
                if S then
                    _U.fn70C = nil
                end
            end
        end
        M1 = _U.fn47(_U.fn36(8731))
        return
    end
end

function _F.fn_66(arg1)
    local B1, C, G, G1, H1, J, J1, K, M1, O1, R1, S, T, Y1, _
    C = A()
    I[C] = arg1
    S = type(I[C])~=_U.fn47(_U.fn36(8585))
    G = S
    if not (S) then
        T = J
        _ = I[C][_U.fn47(_U.fn36(8387))]~=_U.fn47(_U.fn36(8435))
        S = _
        if not (_) then
            K = J
            M1 = not _U.fn70C
            _ = M1
            if not (M1) then
                _ = (I[C][_U.fn47(_U.fn36(8609))]~=_U.fn70C[_U.fn47(_U.fn36(8609))])
            end
            S = _
        end
        G = S
        J = T
    end
    if G then
        return
    else
        T = J
        _ = type(I[C][_U.fn47(_U.fn36(8372))])==_U.fn47(_U.fn36(8585))
        S = _
        if _ then
            S = I[C][_U.fn47(_U.fn36(8372))]
        end
        G = S
        if not (S) then
            G = {}
        end
        S = A()
        I[S] = G
        _ = tonumber(I[C][_U.fn47(_U.fn36(8236))])
        G = _
        if not (_) then
            G = 0
        end
        T = G
        G = "tonumber"
        G = M[G](I[C][_U.fn47(_U.fn36(8863))])
        _ = A()
        I[_] = G
        K = _U.fn70C[_U.fn47(_U.fn36(8373))]
        G = K
        if K then
            G = (_U.fn70C[_U.fn47(_U.fn36(8586))]==T)
        end
        if G then
            G = I[_]
            if G==_U.fn70C[_U.fn47(_U.fn36(8373))] then
                G = _U.fn47
                K = G(_U.fn36(8263))
                G = _U.u_D134[_U.fn47(_U.fn36(8263))]+1
                _U.u_D134[K] = G
            else
                G = _U.fn47
                K = G(_U.fn36(8572))
                G = _U.u_D134[_U.fn47(_U.fn36(8572))]+1
                _U.u_D134[K] = G
                G = _U.fn47
                K = G(_U.fn36(8730))
                G = false
                _U.fn70C[K] = G
            end
        end
        G = _U.fn47
        K = G(_U.fn36(8373))
        G = _U.fn70C
        J1 = _U.fn47(_U.fn36(8586))
        _U.fn70C[K] = nil
        G[J1] = nil
        K = I[_]
        G = K
        if K then
            G = (T==1)
        end
        if G then
            G = _U.fn47
            K = G(_U.fn36(8484))
            M1 = _U.u_D134
            J1 = _U.u_D134[_U.fn47(_U.fn36(8484))]
            G = J1
            if not (J1) then
                G = {}
            end
            M1[K] = G
            G = M.table
            J = G[_U.fn47(_U.fn36(8522))]
            K = _U.u_D134[_U.fn47(_U.fn36(8484))]
            M1 = {[_U.fn47(_U.fn36(8863))]=(I[_]/1000),[_U.fn47(_U.fn36(8584))]=_U.fn70C[_U.fn47(_U.fn36(8584))];[_U.fn47(_U.fn36(8720))]=_U.fn70C[_U.fn47(_U.fn36(8720))];[_U.fn47(_U.fn36(8445))]=_U.fn70C[_U.fn47(_U.fn36(8445))],[_U.fn47(_U.fn36(8340))]=_U.fn70C[_U.fn47(_U.fn36(8340))]}
            G = J(K,M1)
            G = #_U.u_D134[_U.fn47(_U.fn36(8484))]
            if G>20 then
                G = M.table
                G = G[_U.fn47(_U.fn36(8814))](_U.u_D134[_U.fn47(_U.fn36(8484))],1)
            end
        end
        K = I[_]
        G = K
        if K then
            G = (T>=1)
        end
        if G then
            G = _U.fn47
            K = G(_U.fn36(8673))
            G = I[_]-((T-1)*_U.u_D146)
            _U.fn70C[K] = G
        end
        J = _U.fn70C
        G = _U.fn47
        K = G(_U.fn36(8236))
        G = _U.fn70C
        J1 = _U.fn47(_U.fn36(8549))
        M1 = _U.fn70C
        H1 = _U.fn47(_U.fn36(8569))
        B1 = I[S]
        J[K] = T
        G[J1] = B1
        M1[H1] = nil
        M1 = J
        J1 = type(I[S][_U.fn47(_U.fn36(8762))])==_U.fn47(_U.fn36(8585))
        K = J1
        if J1 then
            K = I[S][_U.fn47(_U.fn36(8762))]
        end
        G = K
        if not (K) then
            G = {}
        end
        K = G
        M1 = _U.fn70C[_U.fn47(_U.fn36(8543))]
        G = M1
        if M1 then
            G = (typeof(K[_U.fn70C[_U.fn47(_U.fn36(8543))]])==_U.fn47(_U.fn36(8859)))
        end
        if G then
            G = M.table
            G = G[_U.fn47(_U.fn36(8522))](_U.fn70C[_U.fn47(_U.fn36(8820))],K[_U.fn70C[_U.fn47(_U.fn36(8543))]])
        end
        G = M.typeof
        M1 = G(K[_U.fn70C[_U.fn47(_U.fn36(8683))]])
        G = _U.fn47
        J = M1==G(_U.fn36(8859))
        if J then
            J = _U.fn70C
            G = _U.fn47
            M1 = G(_U.fn36(8800))
            G = K[_U.fn70C[_U.fn47(_U.fn36(8683))]]
            J[M1] = G
        end
        J1 = J
        R1 = type(I[S][_U.fn47(_U.fn36(8533))])==_U.fn47(_U.fn36(8585))
        M1 = R1
        if R1 then
            M1 = I[S][_U.fn47(_U.fn36(8533))]
        end
        J = J1
        G = M1
        if not (M1) then
            G = {}
        end
        M1 = G
        J1 = _U.fn70C[_U.fn47(_U.fn36(8543))]
        G = J1
        if J1 then
            G = M1[_U.fn70C[_U.fn47(_U.fn36(8543))]]
        end
        if G then
            G = M.table
            J = G[_U.fn47(_U.fn36(8522))]
            G = J(_U.fn70C[_U.fn47(_U.fn36(8757))],M1[_U.fn70C[_U.fn47(_U.fn36(8543))]])
        end
        J1 = I[C][_U.fn47(_U.fn36(8502))]==_U.u_D16
        G = J1
        if not (J1) then
            R1 = J
            H1 = type(I[C][_U.fn47(_U.fn36(8709))])==_U.fn47(_U.fn36(8585))
            J1 = H1
            if H1 then
                J1 = (table[_U.fn47(_U.fn36(8427))](I[C][_U.fn47(_U.fn36(8709))],_U.u_D16)~=nil)
            end
            G = J1
            J = R1
        end
        J1 = A()
        H1 = J
        I[J1] = G
        B1 = I[C][_U.fn47(_U.fn36(8623))]==true
        R1 = B1
        if B1 then
            R1 = (100095.5-100095)
        end
        G = R1
        J = H1
        if not (R1) then
            H1 = J
            O1 = I[J1]
            B1 = O1
            G1 = J
            if O1 then
                B1 = 1
            end
            R1 = B1
            if not (B1) then
                R1 = 0
            end
            G = R1
        end
        R1 = G
        G = I[C][_U.fn47(_U.fn36(8623))]
        if G==true then
            G = _U.fn47
            H1 = G(_U.fn36(8819))
            G = _U.u_D134[_U.fn47(_U.fn36(8819))]+1
            _U.u_D134[H1] = G
        else
            if I[J1] then
                G = _U.fn47
                H1 = G(_U.fn36(8352))
                G = _U.u_D134[_U.fn47(_U.fn36(8352))]+1
                _U.u_D134[H1] = G
            else
                G = _U.fn47
                H1 = G(_U.fn36(8852))
                G = _U.u_D134[_U.fn47(_U.fn36(8852))]+1
                _U.u_D134[H1] = G
            end
        end
        G = _U.fn70C
        if G[_U.fn47(_U.fn36(8855))] then
            G = _U.fn47
            H1 = G(_U.fn36(8580))
            G = _U.u_D134[_U.fn47(_U.fn36(8580))]+(R1-_U.fn70C[_U.fn47(_U.fn36(8855))])
            _U.u_D134[H1] = G
            G = _U.fn47
            H1 = G(_U.fn36(8860))
            G = _U.u_D134[_U.fn47(_U.fn36(8860))]+1
            _U.u_D134[H1] = G
            G = _U.fn47
            H1 = G(_U.fn36(8855))
            G = nil
            _U.fn70C[H1] = G
        end
        G = I[C][_U.fn47(_U.fn36(8606))]
        J = G==true
        if J then
            if I[J1] then
                J = _U.u_D134
                G = _U.fn47
                H1 = G(_U.fn36(8385))
                G = _U.u_D134[_U.fn47(_U.fn36(8385))]+1
                J[H1] = G
            else
                G = I[C][_U.fn47(_U.fn36(8623))]
                J = G~=true
                if J then
                    J = _U.u_D134
                    G = _U.fn47
                    H1 = G(_U.fn36(8212))
                    G = _U.u_D134[_U.fn47(_U.fn36(8212))]+1
                    J[H1] = G
                end
            end
        end
        H1 = _U.u_D124
        G = H1
        if H1 then
            B1 = J
            G1 = _U.u_D123
            H1 = G1
            if G1 then
                Y1 = I[_]
                O1 = J
                G1 = Y1
                if Y1 then
                    G1 = _U.fn70C
                end
                H1 = G1
            end
            G = H1
        end
        if G then
            G = M.task
            G = G[_U.fn47(_U.fn36(8701))](function()
                local B1, C, G, J, J1, K, M1, S, T
                G = _U.fn70C
                J = G[_U.fn47(_U.fn36(8683))]
                G = _U.fn70C[_U.fn47(_U.fn36(8543))]
                S = G
                C = J
                T = not C
                G = T
                if not (T) then
                    G = not S
                end
                if G then
                    return
                else
                    G = "pcall"
                    J = M[G]
                    B1 = {J(_U.u_D148,_U.fn_66__,_U.fn_66_S[_U.fn47(_U.fn36(8533))],_U.fn_66_S[_U.fn47(_U.fn36(8384))],_U.fn_66_S[_U.fn47(_U.fn36(8829))],_U.fn_66_S[_U.fn47(_U.fn36(8762))])}
                    T = B1[2]
                    G = B1[1]
                    K = not G
                    G = K
                    if not (K) then
                        G = not T
                    end
                    if G then
                        return
                    else
                        M1 = J
                        J1 = T[_U.fn47(_U.fn36(8655))]
                        K = J1
                        if J1 then
                            K = T[_U.fn47(_U.fn36(8815))]
                        end
                        J = M1
                        G = K
                        if not (K) then
                            G = _U.fn47(_U.fn36(8668))
                        end
                        K = G
                        G = _U.fn_66_C[_U.fn47(_U.fn36(8623))]
                        if G==true then
                            G = _U.fn47(_U.fn36(8668))
                            M1 = G
                        else
                            if _U.fn_66_J1 then
                                M1 = C
                            else
                                M1 = S
                            end
                        end
                        if K==M1 then
                            B1 = _U.fn47(_U.fn36(8778))
                            _U.u_D134[B1] = (_U.u_D134[_U.fn47(_U.fn36(8778))]+1)
                        else
                            B1 = _U.fn47(_U.fn36(8878))
                            _U.u_D134[B1] = (_U.u_D134[_U.fn47(_U.fn36(8878))]+1)
                        end
                        return
                    end
                end
            end)
        end
        N(S)
        N(J1)
        N(C)
        return
    end
end

function _F.fn_67()
    local C, G, G1, H1, J, J1, R1, S, T, _
    local _s = 10
    while _s do
        if _s == 10 then
            G = _U.u_D168
            C = G[1]
            if C then _s = 202 else _s = 1016 end
        elseif _s == 202 then
            G = {C}
            _s = nil
        elseif _s == 1016 then
            G = M.getgc
            J = not G
            if J then _s = 134 else _s = 1331 end
        elseif _s == 134 then
            G = {J}
            _s = nil
        elseif _s == 1331 then
            G = "ipairs"
            J = M[G]
            _ = {J(getgc(true))}
            G = _[1]
            S = _[2]
            T = _[3]
            _ = G
            _s = 1093
        elseif _s == 1093 then
            T,M1 = _(S,T)
            if T then _s = 708 else _s = 12 end
        elseif _s == 708 then
            R1 = type(M1)==_U.fn47(_U.fn36(8585))
            J1 = R1
            if R1 then _s = 263 else _s = 773 end
        elseif _s == 12 then
            G = {J}
            _s = nil
        elseif _s == 263 then
            H1 = J
            G1 = rawget(M1,_U.fn47(_U.fn36(8367)))
            R1 = G1
            if G1 then _s = 493 else _s = 1465 end
        elseif _s == 773 then
            if J1 then _s = 1649 else _s = 82 end
        elseif _s == 493 then
            R1 = rawget(M1,_U.fn47(_U.fn36(8239)))
            _s = 1465
        elseif _s == 1465 then
            J = H1
            J1 = R1
            _s = 773
        elseif _s == 1649 then
            G = {M1}
            _U.u_D168[1] = M1
            _s = nil
        elseif _s == 82 then
            _s = 1093
        else
            _s = nil
        end
    end
    if G then return table.unpack(G) end
end

function _F.fn_68(arg1)
    local B1, C, G, G1, H1, J, J1, K, M1, R1, S, T, Y1, _
    C = arg1
    G = _U.u_D155(C[_U.fn47(_U.fn36(8543))],C[_U.fn47(_U.fn36(8683))])
    S = G
    G = _U.u_D153(S)
    T = G
    _ = A()
    I[_] = {}
    K = function(arg1, arg2)
        local G
        G = #_U.fn_68__+1
        _U.fn_68__[G] = {[_U.fn47(_U.fn36(8660))]=arg1,[_U.fn47(_U.fn36(8487))]=arg2}
    end
    G = C[_U.fn47(_U.fn36(8820))]
    M1 = #G
    G = C[_U.fn47(_U.fn36(8820))]
    J = G[M1]
    G = _U.fn47
    J1 = J
    J = C[G(_U.fn36(8445))]
    if J then
        G = 0.16
        K(S,G)
        G = -593145- -593145
        H1 = 5
        B1 = 1
        G1 = B1<0
        R1 = G-B1
        while true do
            R1 = R1+B1
            G = R1<=H1
            G = not G1 and G
            G = (G1 and (R1>=H1)) or G
            if not (G) then break end
            G = _U.u_D152
            Y1 = G((T+(math[_U.fn47(_U.fn36(8327))]/6))+((R1*math[_U.fn47(_U.fn36(8327))])/3)+(_U.u_D145:NextNumber(-0.3,0.3)))
            G = 0.14
            K(Y1,G)
        end
    else
        if J1 then
            R1 = M1>=2
            G = R1
            if R1 then
                G = (math[_U.fn47(_U.fn36(8482))](_U.u_D156(_U.u_D153(J1),_U.u_D153((C[_U.fn47(_U.fn36(8820))][(M1-1)])))))<math[_U.fn47(_U.fn36(8392))](2)
            end
            H1 = G and 0.8
            G = H1
            if not (H1) then
                G = (-263448+263448.5)
            end
            H1 = G
            K(J1,H1)
            G = 972249+-972248
            B1 = (G-H1)
            G = B1*0.4
            K(S,G)
            G = _U.u_D152
            G1 = G((T+math[_U.fn47(_U.fn36(8392))](5)))
            G = B1*0.2
            K(G1,G)
            G = _U.u_D152
            G1 = G((T-math[_U.fn47(_U.fn36(8392))](5)))
            G = B1*0.2
            K(G1,G)
            G = _U.u_D152
            G1 = G(_U.u_D145:NextNumber(0,(2*math[_U.fn47(_U.fn36(8327))])))
            G = B1*0.2
            K(G1,G)
        else
            G = -331217+331217.5
            K(S,G)
            G = _U.u_D152
            R1 = G((T+math[_U.fn47(_U.fn36(8392))](4)))
            G = 0.15
            K(R1,G)
            G = _U.u_D152
            R1 = G((T-math[_U.fn47(_U.fn36(8392))](4)))
            G = 0.15
            K(R1,G)
            G = _U.u_D152
            R1 = G(_U.u_D145:NextNumber(0,(2*math[_U.fn47(_U.fn36(8327))])))
            G = 0.2
            K(R1,G)
        end
    end
    return I[_]
end

function _F.fn_69(arg1, arg2)
    local C, G, J, J1, K, M1, S, T, _
    J = _U.u_D171
    G = J()
    C = arg1
    S = arg2
    T = A()
    I[T] = G
    _ = I[T]
    G = _
    if _ then
        G = I[T][_U.fn47(_U.fn36(8277))]
    end
    _ = A()
    I[_] = G
    K = I[_]
    G = K
    if K then
        M1 = J
        J1 = I[_][_U.fn47(_U.fn36(8686))]==C[_U.fn47(_U.fn36(8585))]
        K = J1
        if J1 then
            K = not I[_][_U.fn47(_U.fn36(8872))]
        end
        J = M1
        G = K
    end
    if G then
        J = I[_]
        G = _U.fn47
        K = G(_U.fn36(8208))
        G = S
        J[K] = G
        G = "pcall"
        G = M[G](function()
            local G, J
            J = _U.fn_69_T
            G = "_applyArrowDirection"
            G = J[G]
            G = G(J,_U.fn_69__)
        end)
        G = "pcall"
        J = M[G]
        G = J(function()
            local G, J
            G = "_confirmLock"
            J = _U.fn_69_T
            G = J[G]
            G = G(J)
        end)
        K = G
        G = K
        if K then
            G = I[_][_U.fn47(_U.fn36(8872))]
        end
        if G then
            return _U.fn47(_U.fn36(8821))
        else
            K = C[_U.fn47(_U.fn36(8585))]
            G = K
            if K then
                G = _U.fn156(_U.fn47(_U.fn36(8519)),C[_U.fn47(_U.fn36(8585))],S)
            end
            if G then
                return _U.fn47(_U.fn36(8693))
            else
                return J
            end
        end
    else
        K = C[_U.fn47(_U.fn36(8585))]
        G = K
        if K then
            G = _U.fn156(_U.fn47(_U.fn36(8519)),C[_U.fn47(_U.fn36(8585))],S)
        end
        if G then
            return _U.fn47(_U.fn36(8693))
        else
            return J
        end
    end
end

function _F.fn_70(arg1, arg2)
    local D1 = {}
    local A1, B1, C, C1, E1, G, G1, H1, I1, J, J1, K, L1, M1, N1, O1, P1, Q1, R1, S, S1, T, T1, U1, V1, W1, X1, Y1, Z1, _
    local _1
    local _s = 100
    while _s do
        if _s == 100 then
            S = arg2
            C = A()
            I[C] = arg1
            T = J
            K = _U.fn22()
            G = K
            if K then _s = 1105 else _s = 813 end
        elseif _s == 1105 then
            M1 = _U.u_D130[_U.fn47(_U.fn36(8455))]
            K = J
            _ = M1
            if M1 then _s = 610 else _s = 215 end
        elseif _s == 813 then
            J = not G
            if J then _s = 1710 else _s = 1895 end
        elseif _s == 610 then
            J1 = J
            R1 = _U.u_D130[_U.fn47(_U.fn36(8337))]
            M1 = R1
            if R1 then _s = 130 else _s = 1451 end
        elseif _s == 215 then
            G = _
            _s = 813
        elseif _s == 1710 then
            G = {}
            _s = nil
        elseif _s == 1895 then
            T = J
            _ = I[C][_U.fn47(_U.fn36(8847))]
            G = _
            if _ then _s = 944 else _s = 652 end
        elseif _s == 130 then
            B1 = _U.u_D124
            H1 = J
            R1 = B1
            if B1 then _s = 94 else _s = 88 end
        elseif _s == 1451 then
            _ = M1
            _s = 215
        elseif _s == 944 then
            J = G>1
            if J then _s = 604 else _s = 168 end
        elseif _s == 652 then
            G = 1
            _s = 944
        elseif _s == 94 then
            R1 = _U.u_D123
            _s = 88
        elseif _s == 88 then
            M1 = R1
            _s = 1451
        elseif _s == 604 then
            G = {}
            _s = nil
        elseif _s == 168 then
            T = _U.u_D169[_U.u_D130[_U.fn47(_U.fn36(8405))]]
            G = T
            if T then _s = 1980 else _s = 415 end
        elseif _s == 1980 then
            T = G
            _ = J
            M1 = tonumber(S[_U.fn47(_U.fn36(8272))])
            G = M1
            if M1 then _s = 1934 else _s = 464 end
        elseif _s == 415 then
            G = _U.u_D169[_U.fn47(_U.fn36(8210))]
            _s = 1980
        elseif _s == 1934 then
            _ = A()
            I[_] = (G-_U.u_D170)
            G = I[C][_U.fn47(_U.fn36(8683))]
            J = {[G]=I[C][_U.fn47(_U.fn36(8628))];[I[C][_U.fn47(_U.fn36(8543))]]=I[C][_U.fn47(_U.fn36(8602))]}
            K = A()
            I[K] = J
            R1 = {_U.u_D160(I[C])}
            J1 = A()
            M1 = R1[2]
            G = R1[1]
            I[J1] = G
            R1 = A()
            I[R1] = M1
            G = I[C]
            if G[_U.fn47(_U.fn36(8569))] then _s = 515 else _s = 1381 end
        elseif _s == 464 then
            G = (_U.u_D126()+30)
            _s = 1934
        elseif _s == 515 then
            G = _U.u_D161(I[C][_U.fn47(_U.fn36(8569))],I[J1],I[R1],I[C][_U.fn47(_U.fn36(8683))])
            _s = 1381
        elseif _s == 1381 then
            M1 = A()
            J = {}
            G = false
            I[M1] = J
            H1 = G
            B1 = I[C][_U.fn47(_U.fn36(8673))]
            G = B1
            if B1 then _s = 1781 else _s = 1242 end
        elseif _s == 1781 then
            G1 = J
            O1 = I[C][_U.fn47(_U.fn36(8730))]
            B1 = O1
            if O1 then _s = 643 else _s = 1004 end
        elseif _s == 1242 then
            if G then _s = 1705 else _s = 311 end
        elseif _s == 643 then
            B1 = (I[C][_U.fn47(_U.fn36(8236))]>=1)
            _s = 1004
        elseif _s == 1004 then
            G = B1
            J = G1
            _s = 1242
        elseif _s == 1705 then
            J = I[M1]
            G = 29942617%344168
            J[G] = (I[C][_U.fn47(_U.fn36(8673))]+(I[C][_U.fn47(_U.fn36(8236))]*_U.u_D146))
            G = I[C]
            H1 = true
            G1 = _U.fn47(_U.fn36(8373))
            B1 = I[C]
            Y1 = _U.fn47(_U.fn36(8586))
            I1 = I[C][_U.fn47(_U.fn36(8236))]+1
            G[G1] = I[M1][1]
            B1[Y1] = I1
            _s = 933
        elseif _s == 311 then
            G = 1129813270%6173843
            G1 = T[_U.fn47(_U.fn36(8452))]
            O1 = 1
            Y1 = O1<0
            B1 = G-O1
            _s = 1214
        elseif _s == 933 then
            G = _U.u_D173
            B1 = G(I[C])
            G1 = A()
            I[G1] = B1
            G = _U.u_D153
            B1 = G(_U.u_D155(I[C][_U.fn47(_U.fn36(8683))],I[C][_U.fn47(_U.fn36(8543))]))
            O1 = A()
            G = {}
            I[O1] = G
            G = -661504+661504
            I1 = (T[_U.fn47(_U.fn36(8216))]-1)
            C1 = 1
            T1 = C1<0
            Y1 = G-C1
            _s = 1478
        elseif _s == 1214 then
            B1 = B1+O1
            G = B1<=G1
            G = not Y1 and G
            G = (Y1 and (B1>=G1)) or G
            if G then _s = 616 else _s = 96 end
        elseif _s == 1478 then
            Y1 = Y1+C1
            G = Y1<=I1
            G = not T1 and G
            G = (T1 and (Y1>=I1)) or G
            if G then _s = 396 else _s = 1350 end
        elseif _s == 616 then
            G = I[M1]
            G[B1] = (math[_U.fn47(_U.fn36(8374))]((_U.u_D126()*1000)))-_U.u_D145:NextInteger(0,90000)
            _s = 1214
        elseif _s == 96 then
            _s = 933
        elseif _s == 396 then
            G = I[O1]
            A1 = #I[O1]+1
            _1 = {[_U.fn47(_U.fn36(8246))]=(B1+(((2*math[_U.fn47(_U.fn36(8327))])*Y1)/T[_U.fn47(_U.fn36(8216))]));[_U.fn47(_U.fn36(8503))]=0;[_U.fn47(_U.fn36(8751))]=0,[_U.fn47(_U.fn36(8487))]=0}
            G[A1] = _1
            _s = 1478
        elseif _s == 1350 then
            G = I[C][_U.fn47(_U.fn36(8800))]
            if G then _s = 657 else _s = 769 end
        elseif _s == 657 then
            G = I[O1]
            Y1 = #I[O1]+1
            G[Y1] = {[_U.fn47(_U.fn36(8246))]=_U.u_D153(I[C][_U.fn47(_U.fn36(8800))]),[_U.fn47(_U.fn36(8503))]=0,[_U.fn47(_U.fn36(8751))]=0;[_U.fn47(_U.fn36(8487))]=0}
            _s = 769
        elseif _s == 769 then
            G = _U.u_D134
            I1 = _U.fn47(_U.fn36(8472))
            G[I1] = _U.fn47(_U.fn36(8771))
            G = os[_U.fn47(_U.fn36(8826))]
            Y1 = G()
            G = 556959+-556959
            I1 = A()
            I[I1] = G
            S1 = _U.fn47(_U.fn36(8826))
            T1 = A()
            G = os[S1]
            C1 = G()
            A1 = A()
            _U.u_D150 = C1
            G = function()
                local C, G, S, T
                S = _U.fn22()
                G = S
                if S then
                    S = J
                    T = _U.fn70C==_U.fn_70_C
                    C = T
                    if T then
                        C = (_U.fn_70_C[_U.fn47(_U.fn36(8578))]==_U.fn47(_U.fn36(8291)))
                    end
                    G = C
                end
                return G
            end
            I[T1] = G
            _1 = A()
            G = _F.fn_32
            S1 = G
            G = function(arg1)
                local C, G, S, T, _
                C = arg1
                T = J
                _ = C[_U.fn47(_U.fn36(8487))]>0
                S = _
                if _ then
                    S = (C[_U.fn47(_U.fn36(8503))]/C[_U.fn47(_U.fn36(8487))])
                end
                G = S
                if not (S) then
                    G = -1
                end
                return G
            end
            I[A1] = G
            G = function(arg1)
                local C, G, S, T, _
                C = arg1
                T = J
                _ = C[_U.fn47(_U.fn36(8487))]>0
                S = _
                if _ then
                    S = (C[_U.fn47(_U.fn36(8751))]/C[_U.fn47(_U.fn36(8487))])
                end
                G = S
                if not (S) then
                    G = -1
                end
                return G
            end
            I[_1] = G
            G = function()
                local G
                G = M.table
                G = G[_U.fn47(_U.fn36(8265))](_U.fn_70_O1,function(arg1, arg2)
        local C, G, K, S, T, _
        S = arg2
        C = arg1
        G = _U.fn_70_A1(C)
        _ = G
        T = _U.fn_70_A1(S)
        G = math[_U.fn47(_U.fn36(8482))]
        K = G((_-T))
        G = 1e-09
        if K>G then
            return (_>T)
        else
            G = _U.fn_70__1
            K = G(C)
            G = _U.fn_70__1
            return (K>G(S))
        end
    end)
            end
            N1 = G
            G = true
            Q1 = G
            G = M.ipairs
            U1 = {G(I[M1])}
            E1 = U1[2]
            X1 = U1[1]
            W1 = U1[3]
            _s = 45
        elseif _s == 45 then
            W1,U1 = X1(E1,W1)
            if W1 then _s = 772 else _s = 1523 end
        elseif _s == 772 then
            G = M.ipairs
            D1[2] = {G(I[G1])}
            V1 = D1[2][3]
            P1 = D1[2][1]
            Z1 = D1[2][2]
            _s = 1849
        elseif _s == 1523 then
            E1 = J
            N1()
            X1 = Q1
            if Q1 then _s = 17 else _s = 838 end
        elseif _s == 1849 then
            V1,D1[2] = P1(Z1,V1)
            if V1 then _s = 1000 else _s = 250 end
        elseif _s == 17 then
            X1 = (T[_U.fn47(_U.fn36(8479))]>0)
            _s = 838
        elseif _s == 838 then
            J = E1
            if X1 then _s = 1236 else _s = 406 end
        elseif _s == 1000 then
            G = M.ipairs
            D1[7] = {G(I[O1])}
            D1[5] = D1[7][3]
            D1[4] = D1[7][2]
            D1[3] = D1[7][1]
            _s = 343
        elseif _s == 250 then
            if not Q1 then _s = 849 else _s = 1472 end
        elseif _s == 1236 then
            X1 = (2*math[_U.fn47(_U.fn36(8327))])/T[_U.fn47(_U.fn36(8216))]
            E1 = {}
            L1 = math[_U.fn47(_U.fn36(8581))](T[_U.fn47(_U.fn36(8479))],#I[O1])
            P1 = 1
            Z1 = P1<0
            U1 = 1-P1
            _s = 1048
        elseif _s == 406 then
            if not I[T1]() then _s = 1915 else _s = 11 end
        elseif _s == 343 then
            D1[3](D1[4],D1[5])
            if D1[5] then _s = 108 else _s = 1129 end
        elseif _s == 849 then
            _s = 1523
        elseif _s == 1472 then
            _s = 45
        elseif _s == 1048 then
            U1 = U1+P1
            if (Z1 and (U1>=L1)) or (not Z1 and (U1<=L1)) then _s = 453 else _s = 810 end
        elseif _s == 1915 then
            G = {}
            _s = nil
        elseif _s == 11 then
            X1 = I[O1][1]
            L1 = not X1
            E1 = L1
            W1 = J
            if L1 then _s = 852 else _s = 304 end
        elseif _s == 108 then
            G = not I[T1]()
            if G then _s = 904 else _s = 1450 end
        elseif _s == 1129 then
            if not Q1 then _s = 780 else _s = 1655 end
        elseif _s == 453 then
            W1 = U1
            E1[W1] = I[O1][W1]
            _s = 1048
        elseif _s == 810 then
            Z1 = {ipairs(E1)}
            P1 = Z1[3]
            U1 = Z1[2]
            L1 = Z1[1]
            _s = 1519
        elseif _s == 852 then
            J = W1
            if E1 then _s = 384 else _s = 574 end
        elseif _s == 304 then
            E1 = (X1[_U.fn47(_U.fn36(8487))]<=0)
            _s = 852
        elseif _s == 904 then
            G = {}
            _s = nil
        elseif _s == 1450 then
            G = _U.u_D126()>I[_]
            if G then _s = 1285 else _s = 158 end
        elseif _s == 780 then
            _s = 250
        elseif _s == 1655 then
            _s = 1849
        elseif _s == 1519 then
            P1,Z1 = L1(U1,P1)
            if P1 then _s = 1460 else _s = 871 end
        elseif _s == 384 then
            G = {}
            _s = nil
        elseif _s == 574 then
            L1 = _U.u_D172(I[C],_U.u_D152(X1[_U.fn47(_U.fn36(8246))]))
            E1 = I[C]
            P1 = _U.fn47(_U.fn36(8855))
            E1[P1] = I[A1](X1)
            E1 = _U.u_D134
            P1 = _U.fn47(_U.fn36(8381))
            V1 = _U.fn47(_U.fn36(8851))
            D1[1] = math[_U.fn47(_U.fn36(8851))](_U.u_D156(X1[_U.fn47(_U.fn36(8246))],B1))
            D1[2] = _U.fn47(_U.fn36(8544))
            D1[3] = I[A1](X1)
            D1[4] = _U.fn47(_U.fn36(8733))
            Z1 = I[I1]
            D1[6] = _U.fn47(_U.fn36(8822))
            D1[5] = os[_U.fn47(_U.fn36(8826))]()-Y1
            D1[8] = _U.fn47(_U.fn36(8261))
            D1[7] = _U.fn47
            D1[12] = {_U.fn36(8726)}
            D1[11] = J
            D1[9] = D1[7](table.unpack(D1[12]))
            D1[7] = L1
            if L1 then _s = 439 else _s = 837 end
        elseif _s == 1285 then
            G = false
            Q1 = G
            _s = 1129
        elseif _s == 158 then
            D1[18] = {pcall(_U.u_D148,U1,I[K],I[R1],I[J1],{[I[C][_U.fn47(_U.fn36(8683))]]=_U.u_D152(D1[7][_U.fn47(_U.fn36(8246))]),[I[C][_U.fn47(_U.fn36(8543))]]=D1[2][_U.fn47(_U.fn36(8660))]})}
            D1[9] = D1[18][2]
            D1[8] = D1[18][1]
            D1[10] = I[I1]+1
            D1[11] = D1[8]
            D1[12] = J
            I[I1] = D1[10]
            if D1[8] then _s = 1865 else _s = 1554 end
        elseif _s == 1460 then
            D1[4] = {-1;1}
            D1[5] = {ipairs(D1[4])}
            D1[2] = D1[5][2]
            D1[3] = D1[5][3]
            D1[1] = D1[5][1]
            _s = 460
        elseif _s == 871 then
            N1()
            _s = 406
        elseif _s == 439 then
            U1 = {[V1]=D1[1],[D1[2]]=D1[3],[D1[4]]=Z1,[D1[6]]=D1[5];[D1[8]]=H1;[D1[9]]=D1[7];[_U.fn47(_U.fn36(8483))]=Q1,[_U.fn47(_U.fn36(8792))]=_U.u_D128(I[C][_U.fn47(_U.fn36(8602))]),[_U.fn47(_U.fn36(8279))]=_U.u_D128(I[C][_U.fn47(_U.fn36(8628))])}
            E1[P1] = U1
            E1 = _U.u_D133
            P1 = string[_U.fn47(_U.fn36(8255))]
            D1[1] = _U.fn47(_U.fn36(8607))
            V1 = _U.u_D134[_U.fn47(_U.fn36(8381))][_U.fn47(_U.fn36(8851))]
            D1[4] = I[A1](X1)
            N(C)
            E1(P1(D1[1],V1,(D1[4]*100)))
            N(R1)
            N(_)
            N(J1)
            N(G1)
            N(O1)
            N(I1)
            N(A1)
            N(M1)
            N(K)
            G = {}
            N(_1)
            N(T1)
            _s = nil
        elseif _s == 837 then
            D1[7] = _U.fn47(_U.fn36(8834))
            _s = 439
        elseif _s == 1865 then
            D1[11] = D1[9]
            _s = 1554
        elseif _s == 1554 then
            J = D1[12]
            if D1[11] then _s = 1791 else _s = 691 end
        elseif _s == 460 then
            D1[1](D1[2],D1[3])
            if D1[3] then _s = 271 else _s = 874 end
        elseif _s == 1791 then
            D1[16] = {_U.u_D149(D1[9],I[C][_U.fn47(_U.fn36(8683))],I[C][_U.fn47(_U.fn36(8543))])}
            D1[13] = D1[16][2]
            D1[12] = D1[16][1]
            D1[14] = _U.fn47(_U.fn36(8503))
            D1[15] = _U.fn47(_U.fn36(8751))
            D1[16] = _U.fn47(_U.fn36(8487))
            D1[11] = D1[7][_U.fn47(_U.fn36(8503))]+(D1[12]*D1[2][_U.fn47(_U.fn36(8487))])
            D1[17] = D1[7][_U.fn47(_U.fn36(8751))]+(D1[13]*D1[2][_U.fn47(_U.fn36(8487))])
            D1[18] = D1[7][_U.fn47(_U.fn36(8487))]+D1[2][_U.fn47(_U.fn36(8487))]
            _s = 691
        elseif _s == 691 then
            _U.u_D151()
            _s = 343
        elseif _s == 271 then
            D1[5] = {[_U.fn47(_U.fn36(8246))]=(Z1[_U.fn47(_U.fn36(8246))]+((D1[4]*X1)/3)),[_U.fn47(_U.fn36(8503))]=0;[_U.fn47(_U.fn36(8751))]=0,[_U.fn47(_U.fn36(8487))]=0}
            if not S1(D1[5]) then _s = 361 else _s = 1667 end
        elseif _s == 874 then
            _s = 1519
        elseif _s == 361 then
            _s = 874
        elseif _s == 1667 then
            D1[6] = I[O1]
            D1[7] = #I[O1]+1
            _s = 460
        else
            _s = nil
        end
    end
    if G then return table.unpack(G) end
end

function _F.fn_71(arg1, arg2)
    local C, G, J, J1, K, M1, S, T, _
    S = arg2
    C = arg1
    G = _U.u_D141(C)
    T = G
    G = #S
    if G==0 then
        return T
    else
        G = -458567
        J = G- -458567
        G = "ipairs"
        _ = J
        J1 = {M[G](S)}
        K = J1[2]
        M1 = J1[3]
        G = J1[1]
        J1 = G
        while true do
            M1,H1 = J1(K,M1)
            if not (M1) then break end
            _ = (_+_U.u_D142(C,H1))
        end
        return (0.6*T)+((0.4*_)/#S)
    end
end

function _F.fn_72(arg1, arg2)
    local A1, B1, C, C1, E1, G, G1, H1, I1, J, J1, K, M1, N1, O1, R1, S, T, T1, W1, X1, Y1, _, _1
    local _s = 440
    while _s do
        if _s == 440 then
            C = A()
            S = arg2
            I[C] = arg1
            K = _U.fn22()
            T = J
            G = K
            if K then _s = 1550 else _s = 1207 end
        elseif _s == 1550 then
            K = J
            M1 = _U.u_D130[_U.fn47(_U.fn36(8455))]
            _ = M1
            if M1 then _s = 1166 else _s = 362 end
        elseif _s == 1207 then
            if not G then _s = 197 else _s = 632 end
        elseif _s == 1166 then
            _ = _U.u_D130[_U.fn47(_U.fn36(8492))]
            _s = 362
        elseif _s == 362 then
            G = _
            _s = 1207
        elseif _s == 197 then
            G = {}
            _s = nil
        elseif _s == 632 then
            T = typeof(I[C])~=_U.fn47(_U.fn36(8853))
            G = T
            if T then _s = 1135 else _s = 988 end
        elseif _s == 1135 then
            if G then _s = 1177 else _s = 1232 end
        elseif _s == 988 then
            G = (type(S)~=_U.fn47(_U.fn36(8585)))
            _s = 1135
        elseif _s == 1177 then
            G = {}
            _s = nil
        elseif _s == 1232 then
            T = {}
            G = "pairs"
            J = M[G]
            H1 = J
            J1 = J
            B1 = type(S[_U.fn47(_U.fn36(8441))])==_U.fn47(_U.fn36(8585))
            R1 = B1
            if B1 then _s = 1461 else _s = 327 end
        elseif _s == 1461 then
            R1 = S[_U.fn47(_U.fn36(8441))]
            _s = 327
        elseif _s == 327 then
            M1 = R1
            if R1 then _s = 1229 else _s = 432 end
        elseif _s == 1229 then
            J1 = {J1(M1)}
            _ = J1[2]
            K = J1[3]
            G = J1[1]
            M1 = G
            _s = 1989
        elseif _s == 432 then
            R1 = {}
            M1 = R1
            _s = 1229
        elseif _s == 1989 then
            K,R1 = M1(_,K)
            if K then _s = 580 else _s = 32 end
        elseif _s == 580 then
            if type(R1)==_U.fn47(_U.fn36(8510)) then _s = 536 else _s = 1055 end
        elseif _s == 32 then
            if #T==0 then _s = 1741 else _s = 187 end
        elseif _s == 536 then
            J = #T+1
            T[J] = R1
            _s = 1055
        elseif _s == 1055 then
            _s = 1989
        elseif _s == 1741 then
            G = {}
            _s = nil
        elseif _s == 187 then
            K = _U.fn47(_U.fn36(8472))
            _U.u_D134[K] = _U.fn47(_U.fn36(8501))
            J = _U.fn70C
            _ = J
            K = J
            J1 = _U.u_D130[_U.fn47(_U.fn36(8369))]
            M1 = J1
            if J1 then _s = 1931 else _s = 386 end
        elseif _s == 1931 then
            R1 = J
            H1 = tonumber(S[_U.fn47(_U.fn36(8601))])==0
            J1 = H1
            if H1 then _s = 588 else _s = 1855 end
        elseif _s == 386 then
            if M1 then _s = 1707 else _s = 661 end
        elseif _s == 588 then
            G1 = J
            B1 = _
            if _ then _s = 751 else _s = 1225 end
        elseif _s == 1855 then
            J = R1
            M1 = J1
            _s = 386
        elseif _s == 1707 then
            _U.fn156(_U.fn47(_U.fn36(8817)),I[C])
            J = _U.u_D137
            M1 = J(_U.fn47(_U.fn36(8749)),function(arg1)
                local G
                G = _U.fn_72_C
                return (arg1==G)
            end,4)
            J1 = M1
            if M1 then _s = 25 else _s = 498 end
        elseif _s == 661 then
            task[_U.fn47(_U.fn36(8841))](_U.u_D145:NextNumber(0.8,2))
            J1 = J
            R1 = not _U.fn22()
            M1 = R1
            if R1 then _s = 1637 else _s = 609 end
        elseif _s == 751 then
            B1 = _[_U.fn47(_U.fn36(8301))]
            _s = 1225
        elseif _s == 1225 then
            J1 = not B1
            _s = 1855
        elseif _s == 25 then
            H1 = J
            B1 = type(M1[2])==_U.fn47(_U.fn36(8585))
            R1 = B1
            if B1 then _s = 749 else _s = 1951 end
        elseif _s == 498 then
            J = type(J1)==_U.fn47(_U.fn36(8585))
            if J then _s = 715 else _s = 1753 end
        elseif _s == 1637 then
            J = J1
            if M1 then _s = 829 else _s = 633 end
        elseif _s == 609 then
            R1 = _
            H1 = J
            if _ then _s = 465 else _s = 163 end
        elseif _s == 749 then
            R1 = M1[2][_U.fn47(_U.fn36(8353))]
            _s = 1951
        elseif _s == 1951 then
            J1 = R1
            _s = 498
        elseif _s == 715 then
            J = {}
            K = J
            O1 = {pairs(J1)}
            G1 = O1[3]
            B1 = O1[2]
            H1 = O1[1]
            _s = 718
        elseif _s == 1753 then
            _s = 661
        elseif _s == 829 then
            G = {}
            _s = nil
        elseif _s == 633 then
            J1 = A()
            I1 = J
            Y1 = _
            M1 = {}
            I[J1] = M1
            O1 = J
            if _ then _s = 1026 else _s = 71 end
        elseif _s == 465 then
            R1 = (_U.fn70C~=_)
            _s = 163
        elseif _s == 163 then
            M1 = R1
            _s = 1637
        elseif _s == 718 then
            G1,O1 = H1(B1,G1)
            if G1 then _s = 1760 else _s = 1205 end
        elseif _s == 1026 then
            Y1 = _[_U.fn47(_U.fn36(8757))]
            _s = 71
        elseif _s == 71 then
            G1 = Y1
            if Y1 then _s = 510 else _s = 922 end
        elseif _s == 1760 then
            if type(O1)==_U.fn47(_U.fn36(8510)) then _s = 1635 else _s = 646 end
        elseif _s == 1205 then
            _s = 1753
        elseif _s == 510 then
            J = O1
            O1 = {M1(G1)}
            H1 = O1[2]
            B1 = O1[3]
            R1 = O1[1]
            _s = 1565
        elseif _s == 922 then
            G1 = {}
            _s = 510
        elseif _s == 1635 then
            Y1 = #K+1
            K[Y1] = O1
            _s = 646
        elseif _s == 646 then
            _s = 718
        elseif _s == 1565 then
            B1,G1 = R1(H1,B1)
            if B1 then _s = 136 else _s = 50 end
        elseif _s == 136 then
            if not table[_U.fn47(_U.fn36(8427))](I[J1],G1) then _s = 1464 else _s = 1539 end
        elseif _s == 50 then
            R1 = A()
            I[R1] = {}
            M1 = function(arg1, arg2)
                local C, G, K, M1, S, T, _
                local _s = 22
                while _s do
                    if _s == 22 then
                        C = arg1
                        S = arg2
                        G = "ipairs"
                        M1 = {M[G](_U.fn_72_R1)}
                        _ = M1[3]
                        G = M1[1]
                        K = G
                        T = M1[2]
                        _s = 264
                    elseif _s == 264 then
                        _,J1 = K(T,_)
                        if _ then _s = 512 else _s = 1765 end
                    elseif _s == 512 then
                        if J1[_U.fn47(_U.fn36(8728))]==C then _s = 212 else _s = 679 end
                    elseif _s == 1765 then
                        T = #_U.fn_72_R1+1
                        G = {}
                        _U.fn_72_R1[T] = {[_U.fn47(_U.fn36(8728))]=C,[_U.fn47(_U.fn36(8654))]=S,[_U.fn47(_U.fn36(8576))]=_U.u_D175(C,_U.fn_72_J1)}
                        _s = nil
                    elseif _s == 212 then
                        G = {}
                        _s = nil
                    elseif _s == 679 then
                        _s = 264
                    else
                        _s = nil
                    end
                end
                if G then return table.unpack(G) end
            end
            Y1 = {ipairs(T)}
            B1 = Y1[1]
            G1 = Y1[2]
            O1 = Y1[3]
            _s = 1739
        elseif _s == 1464 then
            O1 = I[J1]
            Y1 = #I[J1]+1
            O1[Y1] = G1
            _s = 1539
        elseif _s == 1539 then
            _s = 1565
        elseif _s == 1739 then
            O1,Y1 = B1(G1,O1)
            if O1 then _s = 1658 else _s = 1170 end
        elseif _s == 1658 then
            H1 = O1
            M1(Y1,_U.fn47(_U.fn36(8441)))
            _s = 1739
        elseif _s == 1170 then
            I1 = J
            Y1 = K
            if K then _s = 1575 else _s = 779 end
        elseif _s == 1575 then
            J = I1
            I1 = {H1(Y1)}
            O1 = I1[3]
            B1 = I1[1]
            G1 = I1[2]
            _s = 1125
        elseif _s == 779 then
            Y1 = {}
            _s = 1575
        elseif _s == 1125 then
            O1,Y1 = B1(G1,O1)
            if O1 then _s = 1152 else _s = 1376 end
        elseif _s == 1152 then
            M1(Y1,_U.fn47(_U.fn36(8614)))
            _s = 1125
        elseif _s == 1376 then
            table[_U.fn47(_U.fn36(8265))](I[R1],function(arg1, arg2)
                local G
                G = arg1[_U.fn47(_U.fn36(8576))]
                return (G>arg2[_U.fn47(_U.fn36(8576))])
            end)
            B1 = J
            O1 = J
            Y1 = #I[J1]>0
            G1 = Y1
            if Y1 then _s = 1052 else _s = 669 end
        elseif _s == 1052 then
            G1 = _U.fn47(_U.fn36(8867))
            _s = 669
        elseif _s == 669 then
            H1 = G1
            if G1 then _s = 786 else _s = 473 end
        elseif _s == 786 then
            J = B1
            C1 = I[R1]
            T1 = {ipairs(C1)}
            O1 = T1[1]
            I1 = T1[3]
            Y1 = T1[2]
            _s = 859
        elseif _s == 473 then
            H1 = _U.fn47(_U.fn36(8840))
            _s = 786
        elseif _s == 859 then
            I1,C1 = O1(Y1,I1)
            if I1 then _s = 768 else _s = 428 end
        elseif _s == 768 then
            if C1[_U.fn47(_U.fn36(8654))]==_U.fn47(_U.fn36(8441)) then _s = 148 else _s = 1817 end
        elseif _s == 428 then
            G1 = I[R1][1]
            Y1 = J
            I1 = G1[_U.fn47(_U.fn36(8654))]==_U.fn47(_U.fn36(8614))
            O1 = I1
            if I1 then _s = 1280 else _s = 26 end
        elseif _s == 148 then
            B1 = C1
            _s = 428
        elseif _s == 1817 then
            _s = 859
        elseif _s == 1280 then
            C1 = J
            I1 = B1
            if B1 then _s = 1180 else _s = 1908 end
        elseif _s == 26 then
            J = Y1
            if O1 then _s = 1387 else _s = 1427 end
        elseif _s == 1180 then
            I1 = ((G1[_U.fn47(_U.fn36(8576))]-B1[_U.fn47(_U.fn36(8576))])<0.005)
            _s = 1908
        elseif _s == 1908 then
            O1 = I1
            _s = 26
        elseif _s == 1387 then
            G1 = B1
            _s = 1427
        elseif _s == 1427 then
            I1 = _U.fn47(_U.fn36(8441))
            if G1[_U.fn47(_U.fn36(8654))]==_U.fn47(_U.fn36(8614)) then _s = 1023 else _s = 983 end
        elseif _s == 1023 then
            _U.fn156(_U.fn47(_U.fn36(8324)),I[C],G1[_U.fn47(_U.fn36(8728))])
            if _U.u_D137(_U.fn47(_U.fn36(8577)),function(arg1)
                local G
                G = _U.fn_72_C
                return (arg1==G)
            end,3) then _s = 233 else _s = 117 end
        elseif _s == 983 then
            if I1==_U.fn47(_U.fn36(8441)) then _s = 1674 else _s = 1041 end
        elseif _s == 233 then
            I1 = _U.fn47(_U.fn36(8614))
            if _ then _s = 1514 else _s = 878 end
        elseif _s == 117 then
            Y1 = B1
            A1 = J
            if B1 then _s = 1480 else _s = 634 end
        elseif _s == 1674 then
            _U.fn156(_U.fn47(_U.fn36(8229)),I[C],G1[_U.fn47(_U.fn36(8728))])
            _s = 1041
        elseif _s == 1041 then
            if _ then _s = 399 else _s = 1762 end
        elseif _s == 1514 then
            A1 = _U.fn47(_U.fn36(8301))
            _[A1] = true
            _s = 878
        elseif _s == 878 then
            _s = 145
        elseif _s == 1480 then
            G1 = Y1
            _s = 145
        elseif _s == 634 then
            Y1 = I[R1][1]
            _s = 1480
        elseif _s == 399 then
            A1 = _U.fn47(_U.fn36(8584))
            _[A1] = _U.u_D126()
            _s = 1762
        elseif _s == 1762 then
            _1 = _U.fn47(_U.fn36(8788))
            A1 = {[_U.fn47(_U.fn36(8728))]=G1[_U.fn47(_U.fn36(8728))],[_U.fn47(_U.fn36(8363))]=G1[_U.fn47(_U.fn36(8576))],[_U.fn47(_U.fn36(8341))]=I1,[_U.fn47(_U.fn36(8433))]=H1}
            _U.u_D134[_1] = A1
            _1 = string[_U.fn47(_U.fn36(8255))]
            X1 = _U.fn47(_U.fn36(8824))
            E1 = _U.u_D128(G1[_U.fn47(_U.fn36(8728))])
            W1 = G1[_U.fn47(_U.fn36(8576))]
            N(C)
            N(J1)
            N1 = {_1(X1,E1,I1,H1,(W1*100))}
            N(R1)
            G = {}
            _U.u_D133(table.unpack(N1))
            _s = nil
        elseif _s == 145 then
            _s = 983
        else
            _s = nil
        end
    end
    if G then return table.unpack(G) end
end

function _F.fn_73(arg1)
    local B1, C, G, G1, H1, J, J1, K, M1, O1, R1, S, T, _
    T = J
    _ = _U.u_D123
    C = arg1
    S = _
    if _ then
        K = J
        J1 = J
        R1 = C[_U.fn47(_U.fn36(8387))]==_U.fn47(_U.fn36(8843))
        M1 = R1
        if R1 then
            M1 = _U.u_D123[_U.fn47(_U.fn36(8408))]
        end
        J = J1
        _ = M1
        if not (M1) then
            J1 = J
            R1 = _U.u_D123[_U.fn47(_U.fn36(8742))]
            M1 = R1
            if R1 then
                M1 = _U.u_D123[_U.fn47(_U.fn36(8742))][_U.fn47(_U.fn36(8657))]
            end
            _ = M1
        end
        S = _
    end
    J = T
    G = S or nil
    K = J
    S = G
    M1 = type(S)==_U.fn47(_U.fn36(8585))
    _ = M1
    if M1 then
        _ = S[C[_U.fn47(_U.fn36(8616))]]
    end
    J = K
    M1 = J
    G = _ or nil
    _ = J
    T = G
    J1 = type(T)==_U.fn47(_U.fn36(8585))
    K = J1
    if J1 then
        K = T[_U.fn47(_U.fn36(8473))]
    end
    G = K
    if not (K) then
        G = C[_U.fn47(_U.fn36(8616))]
    end
    J = _
    _ = G
    K = J
    M1 = _U.u_D121[_U.fn47(_U.fn36(8761))]
    G = M1
    if M1 then
        J1 = J
        R1 = _U.u_D121[_U.fn47(_U.fn36(8761))][_U.fn47(_U.fn36(8317))]
        M1 = R1
        if R1 then
            M1 = _U.u_D121[_U.fn47(_U.fn36(8761))][_U.fn47(_U.fn36(8317))][_]
        end
        G = M1
    end
    J = K
    M1 = J
    K = G
    J1 = K
    R1 = J
    if K then
        J1 = tonumber(K[_U.fn47(_U.fn36(8677))])
    end
    G = J1
    if not (J1) then
        G = 0
    end
    J = M1
    J1 = J
    H1 = J
    B1 = type(T)==_U.fn47(_U.fn36(8585))
    R1 = B1
    if B1 then
        G1 = J
        O1 = T[_U.fn47(_U.fn36(8330))]
        B1 = O1
        if not (O1) then
            B1 = T[_U.fn47(_U.fn36(8608))]
        end
        R1 = B1
    end
    M1 = R1
    if not (R1) then
        M1 = _
    end
    return G,M1
end

function _F.fn_74(arg1, arg2)
    local D1 = {}
    local A1, B1, C, C1, E1, G, G1, H1, I1, J, J1, K, L1, M1, N1, O1, P1, Q1, R1, S, S1, T, T1, U1, V1, W1, X1, Y1, _, _1
    local _s = 1321
    while _s do
        if _s == 1321 then
            T = J
            K = _U.fn22()
            G = K
            S = arg2
            C = arg1
            if K then _s = 4 else _s = 436 end
        elseif _s == 4 then
            K = J
            M1 = _U.u_D130[_U.fn47(_U.fn36(8455))]
            _ = M1
            if M1 then _s = 1396 else _s = 577 end
        elseif _s == 436 then
            if not G then _s = 5 else _s = 841 end
        elseif _s == 1396 then
            _ = _U.u_D130[_U.fn47(_U.fn36(8420))]
            _s = 577
        elseif _s == 577 then
            G = _
            _s = 436
        elseif _s == 5 then
            G = {}
            _s = nil
        elseif _s == 841 then
            T = typeof(C)~=_U.fn47(_U.fn36(8853))
            G = T
            if T then _s = 545 else _s = 1107 end
        elseif _s == 545 then
            if G then _s = 451 else _s = 1886 end
        elseif _s == 1107 then
            G = (type(S)~=_U.fn47(_U.fn36(8585)))
            _s = 545
        elseif _s == 451 then
            G = {}
            _s = nil
        elseif _s == 1886 then
            T = {}
            G = "pairs"
            J = M[G]
            H1 = J
            J1 = J
            B1 = type(S[_U.fn47(_U.fn36(8441))])==_U.fn47(_U.fn36(8585))
            R1 = B1
            if B1 then _s = 222 else _s = 416 end
        elseif _s == 222 then
            B1 = S[_U.fn47(_U.fn36(8441))]
            R1 = B1
            _s = 416
        elseif _s == 416 then
            M1 = R1
            if R1 then _s = 1867 else _s = 413 end
        elseif _s == 1867 then
            J = J1
            J1 = {J(M1)}
            _ = J1[2]
            G = J1[1]
            M1 = G
            K = J1[3]
            _s = 1454
        elseif _s == 413 then
            R1 = {}
            M1 = R1
            _s = 1867
        elseif _s == 1454 then
            K,R1 = M1(_,K)
            if K then _s = 469 else _s = 1623 end
        elseif _s == 469 then
            B1 = type(R1)==_U.fn47(_U.fn36(8585))
            H1 = B1
            if B1 then _s = 365 else _s = 1870 end
        elseif _s == 1623 then
            if #T==0 then _s = 1301 else _s = 567 end
        elseif _s == 365 then
            G1 = J
            O1 = type(R1[_U.fn47(_U.fn36(8616))])==_U.fn47(_U.fn36(8510))
            B1 = O1
            if O1 then _s = 1703 else _s = 309 end
        elseif _s == 1870 then
            if H1 then _s = 319 else _s = 1234 end
        elseif _s == 1301 then
            G = {}
            _s = nil
        elseif _s == 567 then
            K = _U.fn47(_U.fn36(8472))
            _U.u_D134[K] = _U.fn47(_U.fn36(8504))
            _ = _U.fn70C
            J = _U.fn47
            K = J(_U.fn36(8827))
            M1 = _
            if _ then _s = 529 else _s = 166 end
        elseif _s == 1703 then
            Y1 = J
            I1 = R1[_U.fn47(_U.fn36(8387))]==_U.fn47(_U.fn36(8843))
            O1 = I1
            if I1 then _s = 729 else _s = 530 end
        elseif _s == 309 then
            H1 = B1
            J = G1
            _s = 1870
        elseif _s == 319 then
            J = #T+1
            G1 = _U.fn47(_U.fn36(8387))
            B1 = R1[_U.fn47(_U.fn36(8387))]
            T[J] = {[G1]=B1,[_U.fn47(_U.fn36(8616))]=R1[_U.fn47(_U.fn36(8616))];[_U.fn47(_U.fn36(8503))]=0;[_U.fn47(_U.fn36(8487))]=0}
            _s = 1234
        elseif _s == 1234 then
            _s = 1454
        elseif _s == 529 then
            R1 = J
            B1 = _U.fn47
            H1 = _[B1(_U.fn36(8549))]
            J1 = H1
            if H1 then _s = 218 else _s = 1111 end
        elseif _s == 166 then
            if M1 then _s = 377 else _s = 1776 end
        elseif _s == 729 then
            B1 = O1
            _s = 309
        elseif _s == 530 then
            O1 = (R1[_U.fn47(_U.fn36(8387))]==_U.fn47(_U.fn36(8520)))
            _s = 729
        elseif _s == 218 then
            B1 = J
            G1 = _[_U.fn47(_U.fn36(8543))]
            H1 = G1
            if G1 then _s = 1075 else _s = 1315 end
        elseif _s == 1111 then
            M1 = J1
            _s = 166
        elseif _s == 377 then
            M1 = _[_U.fn47(_U.fn36(8549))]
            J1 = {}
            H1 = _[_U.fn47(_U.fn36(8673))]
            R1 = H1
            if H1 then _s = 1794 else _s = 1706 end
        elseif _s == 1776 then
            H1 = {ipairs(T)}
            R1 = H1[3]
            M1 = H1[1]
            J1 = H1[2]
            _s = 600
        elseif _s == 1075 then
            Y1 = _U.u_D124
            O1 = J
            G1 = Y1
            if Y1 then _s = 127 else _s = 1507 end
        elseif _s == 1315 then
            J1 = H1
            _s = 1111
        elseif _s == 1794 then
            R1 = _[_U.fn47(_U.fn36(8730))]
            _s = 1706
        elseif _s == 1706 then
            if R1 then _s = 1830 else _s = 337 end
        elseif _s == 600 then
            R1,B1 = M1(J1,R1)
            if R1 then _s = 778 else _s = 119 end
        elseif _s == 127 then
            G1 = _U.u_D123
            _s = 1507
        elseif _s == 1507 then
            H1 = G1
            _s = 1315
        elseif _s == 1830 then
            J1[1] = (_[_U.fn47(_U.fn36(8673))]+(_[_U.fn47(_U.fn36(8236))]*_U.u_D146))
            _s = 337
        elseif _s == 337 then
            _s = 1271
        elseif _s == 778 then
            Y1 = _U.fn47(_U.fn36(8677))
            B1[Y1] = _U.u_D177(B1)
            _s = 600
        elseif _s == 119 then
            table[_U.fn47(_U.fn36(8265))](T,function(arg1, arg2)
                local C, G, J, J1, K, M1, S, T, _
                _ = J
                S = arg2
                C = arg1
                K = C[_U.fn47(_U.fn36(8487))]>0
                T = K
                if K then
                    T = (C[_U.fn47(_U.fn36(8503))]/C[_U.fn47(_U.fn36(8487))])
                end
                G = T
                J = _
                if not (T) then
                    G = 0
                end
                K = J
                M1 = S[_U.fn47(_U.fn36(8487))]>0
                _ = M1
                if M1 then
                    _ = (S[_U.fn47(_U.fn36(8503))]/S[_U.fn47(_U.fn36(8487))])
                end
                T = _
                if not (_) then
                    T = 0
                end
                _ = G
                G = math[_U.fn47(_U.fn36(8482))]
                K = G((_-T))
                G = 0.03
                J = K>G
                if J then
                    return (_>T)
                else
                    K = J
                    M1 = C[_U.fn47(_U.fn36(8677))]
                    G = M1
                    if not (M1) then
                        G = 0
                    end
                    M1 = K
                    J1 = S[_U.fn47(_U.fn36(8677))]
                    K = J1
                    if not (J1) then
                        K = 0
                    end
                    return (G>K)
                end
            end)
            M1 = T[1]
            if not _U.fn22() then _s = 1324 else _s = 206 end
        elseif _s == 1271 then
            J = #J1<4
            if J then _s = 243 else _s = 1172 end
        elseif _s == 1324 then
            G = {}
            _s = nil
        elseif _s == 206 then
            _U.fn156(_U.fn47(_U.fn36(8517)),C,{[_U.fn47(_U.fn36(8387))]=M1[_U.fn47(_U.fn36(8387))],[_U.fn47(_U.fn36(8616))]=M1[_U.fn47(_U.fn36(8616))]})
            if _ then _s = 1942 else _s = 1884 end
        elseif _s == 243 then
            J = #J1+1
            J1[J] = (math[_U.fn47(_U.fn36(8374))]((_U.u_D126()*1000)))-_U.u_D145:NextInteger(0,90000)
            _s = 1271
        elseif _s == 1172 then
            H1 = J
            B1 = _[_U.fn47(_U.fn36(8800))]
            R1 = B1
            if B1 then _s = 659 else _s = 1771 end
        elseif _s == 1942 then
            J1 = _U.fn47(_U.fn36(8569))
            _[J1] = {[_U.fn47(_U.fn36(8387))]=M1[_U.fn47(_U.fn36(8387))],[_U.fn47(_U.fn36(8616))]=M1[_U.fn47(_U.fn36(8616))]}
            _s = 1884
        elseif _s == 1884 then
            H1 = {_U.u_D177(M1)}
            R1 = H1[2]
            J = _U.u_D134
            B1 = _U.fn47(_U.fn36(8723))
            I1 = _U.fn47(_U.fn36(8739))
            C1 = tostring(R1)
            T1 = _U.fn47(_U.fn36(8433))
            N1 = J
            S1 = _U.fn47(_U.fn36(8544))
            Q1 = M1[_U.fn47(_U.fn36(8487))]>0
            _1 = Q1
            if Q1 then _s = 1979 else _s = 89 end
        elseif _s == 659 then
            J = {R1,_U.u_D155(_[_U.fn47(_U.fn36(8683))],_[_U.fn47(_U.fn36(8543))])}
            B1 = J
            R1 = J
            G1 = _[_U.fn47(_U.fn36(8820))][#_[_U.fn47(_U.fn36(8820))]]
            H1 = G1
            if G1 then _s = 1090 else _s = 743 end
        elseif _s == 1771 then
            R1 = _U.u_D155(_[_U.fn47(_U.fn36(8683))],_[_U.fn47(_U.fn36(8543))])
            _s = 659
        elseif _s == 1979 then
            _1 = (M1[_U.fn47(_U.fn36(8503))]/M1[_U.fn47(_U.fn36(8487))])
            _s = 89
        elseif _s == 89 then
            N1[B1] = {[I1]=C1,[T1]=K;[S1]=(_1 or nil)}
            C1 = _U.fn47(_U.fn36(8810))
            tostring(R1)
            _U.u_D133((C1..T1))
            G = {}
            _s = nil
        elseif _s == 1090 then
            J = {H1,_U.u_D155(_[_U.fn47(_U.fn36(8543))],_[_U.fn47(_U.fn36(8683))])}
            H1 = J
            G1 = os[_U.fn47(_U.fn36(8826))]()
            Y1 = _U.fn47
            B1 = math[Y1(_U.fn36(8539))]
            T1 = _U.fn47
            I1 = math[T1(_U.fn36(8581))]
            _1 = J
            Q1 = tonumber(S[_U.fn47(_U.fn36(8289))])
            A1 = Q1
            if Q1 then _s = 1362 else _s = 1679 end
        elseif _s == 743 then
            H1 = _U.u_D155(_[_U.fn47(_U.fn36(8543))],_[_U.fn47(_U.fn36(8683))])
            _s = 1090
        elseif _s == 1362 then
            B1 = (G1+(B1(Y1,I1(T1,(A1-8)))))
            _U.u_D150 = os[_U.fn47(_U.fn36(8826))]()
            C1 = {ipairs(T)}
            O1 = C1[1]
            I1 = C1[3]
            Y1 = C1[2]
            _s = 1936
        elseif _s == 1679 then
            A1 = 20
            _s = 1362
        elseif _s == 1936 then
            I1,T1 = O1(Y1,I1)
            if I1 then _s = 422 else _s = 448 end
        elseif _s == 422 then
            _1 = {_U.u_D160(_)}
            S1 = _1[1]
            A1 = _1[2]
            E1 = _U.fn36
            _U.u_D161(T1,S1,A1,_[_U.fn47(E1(8683))])
            X1 = {ipairs(J1)}
            _1 = X1[1]
            Q1 = X1[3]
            N1 = X1[2]
            _s = 1115
        elseif _s == 448 then
            K = _U.fn47(_U.fn36(8687))
            _s = 1776
        elseif _s == 1115 then
            Q1,E1 = _1(N1,Q1)
            if Q1 then _s = 1318 else _s = 667 end
        elseif _s == 1318 then
            P1 = {ipairs(R1)}
            U1 = P1[3]
            W1 = P1[1]
            L1 = P1[2]
            _s = 28
        elseif _s == 667 then
            _s = 1936
        elseif _s == 28 then
            U1,Z1 = W1(L1,U1)
            if U1 then _s = 728 else _s = 1731 end
        elseif _s == 728 then
            D1[3] = {ipairs(H1)}
            D1[1] = D1[3][2]
            D1[2] = D1[3][3]
            V1 = D1[3][1]
            _s = 736
        elseif _s == 1731 then
            _s = 1115
        elseif _s == 736 then
            V1(D1[1],D1[2])
            if D1[2] then _s = 481 else _s = 1017 end
        elseif _s == 481 then
            D1[9] = _U.fn47
            D1[6] = os[D1[9](_U.fn36(8826))]()>B1
            D1[5] = D1[6]
            if D1[6] then _s = 945 else _s = 525 end
        elseif _s == 1017 then
            _s = 28
        elseif _s == 945 then
            if D1[5] then _s = 379 else _s = 1412 end
        elseif _s == 525 then
            D1[5] = not _U.fn22()
            _s = 945
        elseif _s == 379 then
            _s = 1017
        elseif _s == 1412 then
            D1[12] = {pcall(_U.u_D148,E1,M1[_U.fn47(_U.fn36(8533))],A1,S1,{[_[_U.fn47(_U.fn36(8683))]]=Z1;[_[_U.fn47(_U.fn36(8543))]]=D1[4]})}
            D1[5] = D1[12][1]
            D1[8] = D1[12][2]
            D1[7] = D1[5]
            D1[6] = D1[8]
            if D1[5] then _s = 316 else _s = 1498 end
        elseif _s == 316 then
            D1[7] = D1[6]
            _s = 1498
        elseif _s == 1498 then
            if D1[7] then _s = 597 else _s = 1686 end
        elseif _s == 597 then
            D1[7] = _U.u_D149(D1[6],_[_U.fn47(_U.fn36(8683))],_[_U.fn47(_U.fn36(8543))])
            D1[8] = _U.fn47(_U.fn36(8503))
            D1[9] = _U.fn47(_U.fn36(8487))
            J = T1[_U.fn47(_U.fn36(8503))]+D1[7]
            D1[10] = T1[_U.fn47(_U.fn36(8487))]+1
            T1[D1[8]] = J
            T1[D1[9]] = D1[10]
            _s = 1686
        elseif _s == 1686 then
            _U.u_D151()
            _s = 736
        else
            _s = nil
        end
    end
    if G then return table.unpack(G) end
end

function _F.fn_75(arg1, arg2)
    local C, G, J, S
    C = A()
    I[C] = arg1
    S = A()
    I[S] = arg2
    G = M.task
    J = G[_U.fn47(_U.fn36(8701))]
    N(S)
    G = J(function()
        local C, G, K
        G = "pcall"
        K = {M[G](_U.u_D162,_U.fn_75_C,_U.fn_75_S)}
        C = K[2]
        G = K[1]
        if not G then
            K = _U.fn47(_U.fn36(8335))
            tostring(C)
            G = _U.u_D133((K..M1))
        end
    end)
end

function _F.fn_76(arg1, arg2)
    local C, G, S, _
    S = A()
    C = A()
    I[C] = arg1
    I[S] = arg2
    G = M.task
    _ = _U.fn47(_U.fn36(8701))
    N(C)
    N(S)
    G = G[_](function()
        local C, G, K
        G = "pcall"
        K = {M[G](_U.u_D163,_U.fn_76_C,_U.fn_76_S)}
        C = K[2]
        G = K[1]
        if not G then
            K = _U.fn47(_U.fn36(8810))
            tostring(C)
            G = _U.u_D133((K..M1))
        end
    end)
end

function _F.fn_77(arg1, arg2, arg3, arg4)
    local B1, G, J1, K, M1, R1, S, _
    S = arg2
    _ = arg4
    K = arg1==_U.fn47(_U.fn36(8481))
    G = K
    if K then
        M1 = J
        J1 = type(_)==_U.fn47(_U.fn36(8585))
        K = J1
        if J1 then
            K = (_[_U.fn47(_U.fn36(8617))]==_U.fn47(_U.fn36(8508)))
        end
        G = K
    end
    if G then
        G = _U.fn47
        K = G(_U.fn36(8521))
        R1 = _U.u_D134
        M1 = _U.u_D134[_U.fn47(_U.fn36(8521))]
        B1 = tonumber(S)
        J1 = B1
        if not (B1) then
            J1 = 0
        end
        G = M1+J1
        R1[K] = G
    end
end

function _F.fn_78()
    local G
    G = _U.u_D133(_U.fn47(_U.fn36(8252)))
end

function _F.fn_79(arg1, arg2)
    local C, G, S
    C = A()
    I[C] = arg1
    S = A()
    I[S] = arg2
    G = M.task
    G = G[_U.fn47(_U.fn36(8701))](function()
        local C, G, T
        while true do
            G = _U.fn22()
            if not (G) then break end
            G = "pcall"
            T = {M[G](_U.fn_79_S)}
            C = T[2]
            G = T[1]
            if not G then
                G = _U.u_D133(tostring(C))
            end
            G = M.task
            G = G[_U.fn47(_U.fn36(8841))](_U.fn_79_C)
        end
    end)
    N(S)
    N(C)
end

function _F.fn_80()
    local C, G, K, M1, T, _
    C = _U.fn70C~=nil
    G = C
    if C then
        T = _U.u_D181
        K = J
        M1 = _U.fn70C[_U.fn47(_U.fn36(8578))]
        _ = M1
        if not (M1) then
            _ = _U.fn47(_U.fn36(8395))
        end
        G = (T[_]==true)
    end
    return G
end

function _F.fn_81()
    local B1, C, G, G1, H1, J, J1, K, M1, R1, S, T, _
    C = J
    S = _U.u_D130[_U.fn47(_U.fn36(8455))]
    G = S
    if S then
        G = _U.u_D130[_U.fn47(_U.fn36(8329))]
    end
    if not G then
        return
    else
        G = _U.u_D14
        C = G:GetAttribute(_U.fn47(_U.fn36(8217)))
        G = true
        C = (C==G)
        J = not C
        if J then
            G = _U.u_D180
            if not G() then
                G = _U.fn47
                S = G(_U.fn36(8472))
                G = _U.fn47
                _U.u_D134[S] = G(_U.fn36(8253))
            end
            G = os[_U.fn47(_U.fn36(8826))]()-_U.u_D184
            if G>8 then
                G = M.os
                G = G[_U.fn47(_U.fn36(8826))]()
                _U.u_D184 = G
                _U.fn156(_U.fn47(_U.fn36(8546)))
                T = _U.fn47(_U.fn36(8237))
                _U.u_D134[T] = (_U.u_D134[_U.fn47(_U.fn36(8237))]+1)
            end
        else
            T = _U.fn70C
            S = T
            if T then
                _ = J
                K = _U.fn70C[_U.fn47(_U.fn36(8578))]==_U.fn47(_U.fn36(8793))
                T = K
                if K then
                    M1 = J
                    J1 = _U.fn70C[_U.fn47(_U.fn36(8649))]
                    K = J1
                    if J1 then
                        R1 = J
                        H1 = _U.u_D130[_U.fn47(_U.fn36(8463))]>0
                        J1 = H1
                        if H1 then
                            B1 = J
                            G1 = (os[_U.fn47(_U.fn36(8826))]()-_U.fn70C[_U.fn47(_U.fn36(8649))])>_U.u_D130[_U.fn47(_U.fn36(8463))]
                            H1 = G1
                            if G1 then
                                H1 = ((os[_U.fn47(_U.fn36(8826))]()-_U.u_D182)>30)
                            end
                            J1 = H1
                        end
                        K = J1
                    end
                    T = K
                end
                S = T
            end
            if S then
                _U.u_D182 = os[_U.fn47(_U.fn36(8826))]()
                _ = _U.fn47(_U.fn36(8649))
                _U.fn70C[_] = nil
                _U.fn156(_U.fn47(_U.fn36(8776)))
                _U.u_D133(_U.fn47(_U.fn36(8512)))
            else
                _ = _U.fn70C
                T = _
                if _ then
                    T = not _U.u_D180()
                end
                if T then
                    J = _U.u_D134
                    K = J
                    J1 = J
                    _ = _U.fn47(_U.fn36(8472))
                    R1 = _U.fn70C[_U.fn47(_U.fn36(8578))]==_U.fn47(_U.fn36(8793))
                    M1 = R1
                    if R1 then
                        M1 = _U.fn47(_U.fn36(8357))
                    end
                    T = M1
                    if not (M1) then
                        T = tostring(_U.fn70C[_U.fn47(_U.fn36(8578))]):lower()
                    end
                    K[_] = T
                end
            end
        end
        return
    end
end

function _F.fn_82()
    local G
    G = _U.u_D139(false)
end

function _F.fn_83()
    local D1 = {}
    local A1, B1, C, C1, E1, G, G1, H1, I1, J, J1, K, L1, M1, N1, O1, P1, Q1, R1, S, S1, T, T1, U1, V1, W1, X1, Y1, Z1, _
    local _1
    local _s = 1471
    while _s do
        if _s == 1471 then
            C = not _U.u_D130[_U.fn47(_U.fn36(8455))]
            G = C
            if C then _s = 1925 else _s = 919 end
        elseif _s == 1925 then
            if G then _s = 820 else _s = 74 end
        elseif _s == 919 then
            G = not _U.u_D130[_U.fn47(_U.fn36(8323))]
            _s = 1925
        elseif _s == 820 then
            G = {}
            _s = nil
        elseif _s == 74 then
            J = _U.u_D120
            G = J()
            T = J
            C = G
            _ = type(C[_U.fn47(_U.fn36(8231))])==_U.fn47(_U.fn36(8585))
            S = _
            if _ then _s = 1181 else _s = 1337 end
        elseif _s == 1181 then
            S = C[_U.fn47(_U.fn36(8231))]
            _s = 1337
        elseif _s == 1337 then
            J = T
            G = S
            if S then _s = 1599 else _s = 1969 end
        elseif _s == 1599 then
            S = G
            _ = J
            K = type(S[_U.fn47(_U.fn36(8438))])==_U.fn47(_U.fn36(8585))
            T = K
            if K then _s = 1221 else _s = 1991 end
        elseif _s == 1969 then
            G = {}
            _s = 1599
        elseif _s == 1221 then
            T = S[_U.fn47(_U.fn36(8438))]
            _s = 1991
        elseif _s == 1991 then
            G = T
            if T then _s = 1019 else _s = 753 end
        elseif _s == 1019 then
            T = G
            G = "ipairs"
            J = M[G]
            B1 = _U.u_D125
            J1 = J
            H1 = J
            R1 = B1
            if B1 then _s = 1833 else _s = 341 end
        elseif _s == 753 then
            G = {}
            _s = 1019
        elseif _s == 1833 then
            G1 = J
            O1 = _U.u_D125[_U.fn47(_U.fn36(8525))]
            B1 = O1
            if O1 then _s = 1322 else _s = 865 end
        elseif _s == 341 then
            M1 = R1
            if R1 then _s = 372 else _s = 544 end
        elseif _s == 1322 then
            B1 = _U.u_D125[_U.fn47(_U.fn36(8525))]()
            _s = 865
        elseif _s == 865 then
            R1 = B1
            _s = 341
        elseif _s == 372 then
            J = J1
            J1 = {J(M1)}
            _ = J1[2]
            K = J1[3]
            G = J1[1]
            M1 = G
            _s = 598
        elseif _s == 544 then
            R1 = {}
            M1 = R1
            _s = 372
        elseif _s == 598 then
            K,R1 = M1(_,K)
            if K then _s = 352 else _s = 1553 end
        elseif _s == 352 then
            B1 = _U.fn47(_U.fn36(8448))
            O1 = tostring(S[_U.fn47(_U.fn36(8286))])
            I1 = _U.fn47(_U.fn36(8642))
            tostring(R1[_U.fn47(_U.fn36(8370))])
            J = B1..H1
            H1 = J
            Y1 = J
            C1 = tonumber(S[_U.fn47(_U.fn36(8566))])
            O1 = C1
            if C1 then _s = 1220 else _s = 1265 end
        elseif _s == 1553 then
            M1 = J
            J1 = type(C[_U.fn47(_U.fn36(8499))])==_U.fn47(_U.fn36(8585))
            K = J1
            if J1 then _s = 170 else _s = 591 end
        elseif _s == 1220 then
            I1 = Y1
            T1 = tonumber(R1[_U.fn47(_U.fn36(8563))])
            Y1 = T1
            if T1 then _s = 1858 else _s = 330 end
        elseif _s == 1265 then
            O1 = 0
            _s = 1220
        elseif _s == 170 then
            K = C[_U.fn47(_U.fn36(8499))]
            _s = 591
        elseif _s == 591 then
            _ = K
            if K then _s = 1697 else _s = 1620 end
        elseif _s == 1858 then
            G1 = O1>=Y1
            J = I1
            B1 = G1
            if G1 then _s = 1434 else _s = 1156 end
        elseif _s == 330 then
            Y1 = 1000000000
            _s = 1858
        elseif _s == 1697 then
            H1 = ipairs
            G1 = ipairs
            O1 = _U.u_D121[_U.fn47(_U.fn36(8499))]
            B1 = O1
            if O1 then _s = 1505 else _s = 953 end
        elseif _s == 1620 then
            _ = {}
            _s = 1697
        elseif _s == 1434 then
            O1 = J
            Y1 = not T[tostring(R1[_U.fn47(_U.fn36(8370))])]
            G1 = Y1
            if Y1 then _s = 1850 else _s = 537 end
        elseif _s == 1156 then
            if B1 then _s = 14 else _s = 722 end
        elseif _s == 1505 then
            B1 = _U.u_D121[_U.fn47(_U.fn36(8499))][_U.fn47(_U.fn36(8795))]
            _s = 953
        elseif _s == 953 then
            R1 = B1
            if B1 then _s = 1950 else _s = 461 end
        elseif _s == 1850 then
            G1 = not _U.u_D183[H1]
            _s = 537
        elseif _s == 537 then
            J = O1
            B1 = G1
            _s = 1156
        elseif _s == 14 then
            _U.u_D183[H1] = true
            B1 = _U.fn157(_U.fn47(_U.fn36(8716)),R1[_U.fn47(_U.fn36(8370))])
            O1 = type(B1)==_U.fn47(_U.fn36(8585))
            G1 = O1
            if O1 then _s = 649 else _s = 1848 end
        elseif _s == 722 then
            _s = 598
        elseif _s == 1950 then
            J = H1
            H1 = {J(R1)}
            J1 = H1[3]
            M1 = H1[2]
            K = H1[1]
            _s = 1097
        elseif _s == 461 then
            R1 = {}
            _s = 1950
        elseif _s == 649 then
            G1 = B1[_U.fn47(_U.fn36(8293))]
            _s = 1848
        elseif _s == 1848 then
            if G1 then _s = 605 else _s = 1704 end
        elseif _s == 1097 then
            J1,H1 = K(M1,J1)
            if J1 then _s = 1693 else _s = 924 end
        elseif _s == 605 then
            O1 = _U.fn47(_U.fn36(8323))
            _U.u_D134[O1] = (_U.u_D134[_U.fn47(_U.fn36(8323))]+1)
            I1 = _U.fn47(_U.fn36(8615))
            T1 = tostring(R1[_U.fn47(_U.fn36(8370))])
            _U.fn47(_U.fn36(8396))
            _U.u_D133((I1..Y1))
            _s = 1704
        elseif _s == 1704 then
            J = task[_U.fn47(_U.fn36(8841))]
            J(1)
            _s = 722
        elseif _s == 1693 then
            O1 = J
            Y1 = _[_U.fn47(_U.fn36(8294))]
            G1 = Y1
            if Y1 then _s = 437 else _s = 637 end
        elseif _s == 924 then
            J = os[_U.fn47(_U.fn36(8826))]()>_U.u_D184
            if J then _s = 204 else _s = 317 end
        elseif _s == 437 then
            G1 = tonumber(_[_U.fn47(_U.fn36(8294))][H1[_U.fn47(_U.fn36(8473))]])
            _s = 637
        elseif _s == 637 then
            B1 = G1
            if G1 then _s = 1292 else _s = 1515 end
        elseif _s == 204 then
            K = J
            B1 = pairs
            O1 = pairs
            Y1 = C[_U.fn47(_U.fn36(8500))]
            G1 = Y1
            if Y1 then _s = 1215 else _s = 720 end
        elseif _s == 317 then
            J1 = J
            H1 = J
            B1 = type(C[_U.fn47(_U.fn36(8737))])==_U.fn47(_U.fn36(8585))
            R1 = B1
            if B1 then _s = 1752 else _s = 1305 end
        elseif _s == 1292 then
            O1 = _U.fn47(_U.fn36(8755))
            I1 = tostring(_[_U.fn47(_U.fn36(8286))])
            T1 = _U.fn47(_U.fn36(8642))
            tostring(H1[_U.fn47(_U.fn36(8473))])
            J = O1..G1
            C1 = J
            G1 = J
            S1 = tonumber(H1[_U.fn47(_U.fn36(8233))])
            I1 = S1
            if S1 then _s = 681 else _s = 1203 end
        elseif _s == 1515 then
            B1 = 0
            _s = 1292
        elseif _s == 1215 then
            G1 = C[_U.fn47(_U.fn36(8500))][_U.fn47(_U.fn36(8507))]
            _s = 720
        elseif _s == 720 then
            H1 = G1
            if G1 then _s = 150 else _s = 371 end
        elseif _s == 1752 then
            R1 = C[_U.fn47(_U.fn36(8737))]
            _s = 1305
        elseif _s == 1305 then
            K = R1
            if R1 then _s = 1537 else _s = 1196 end
        elseif _s == 681 then
            J = C1
            Y1 = B1>=I1
            O1 = Y1
            if Y1 then _s = 1508 else _s = 996 end
        elseif _s == 1203 then
            I1 = 1000000000
            _s = 681
        elseif _s == 150 then
            J = B1
            B1 = {J(H1)}
            R1 = B1[3]
            J1 = B1[2]
            M1 = B1[1]
            _s = 1914
        elseif _s == 371 then
            H1 = {}
            _s = 150
        elseif _s == 1537 then
            J = J1
            B1 = J
            R1 = J
            G1 = type(K[_U.fn47(_U.fn36(8438))])==_U.fn47(_U.fn36(8585))
            H1 = G1
            if G1 then _s = 570 else _s = 109 end
        elseif _s == 1196 then
            K = {}
            _s = 1537
        elseif _s == 1508 then
            I1 = J
            S1 = J
            A1 = _[_U.fn47(_U.fn36(8438))]
            T1 = A1
            if A1 then _s = 1410 else _s = 854 end
        elseif _s == 996 then
            if O1 then _s = 259 else _s = 1124 end
        elseif _s == 1914 then
            R1,B1 = M1(J1,R1)
            if R1 then _s = 369 else _s = 766 end
        elseif _s == 570 then
            H1 = K[_U.fn47(_U.fn36(8438))]
            _s = 109
        elseif _s == 109 then
            J1 = H1
            if H1 then _s = 882 else _s = 1060 end
        elseif _s == 1410 then
            T1 = _[_U.fn47(_U.fn36(8438))][H1[_U.fn47(_U.fn36(8473))]]
            _s = 854
        elseif _s == 854 then
            C1 = not T1
            Y1 = C1
            if C1 then _s = 931 else _s = 1814 end
        elseif _s == 259 then
            _U.u_D183[G1] = true
            O1 = _U.fn157(_U.fn47(_U.fn36(8779)),H1[_U.fn47(_U.fn36(8473))])
            I1 = type(O1)==_U.fn47(_U.fn36(8585))
            Y1 = I1
            if I1 then _s = 1494 else _s = 565 end
        elseif _s == 1124 then
            _s = 1097
        elseif _s == 369 then
            O1 = type(B1)==_U.fn47(_U.fn36(8585))
            G1 = O1
            if O1 then _s = 398 else _s = 832 end
        elseif _s == 766 then
            if K then _s = 1803 else _s = 1359 end
        elseif _s == 882 then
            H1 = R1
            G1 = tonumber(K[_U.fn47(_U.fn36(8629))])
            R1 = G1
            if G1 then _s = 576 else _s = 985 end
        elseif _s == 1060 then
            J1 = {}
            _s = 882
        elseif _s == 931 then
            Y1 = not _U.u_D183[G1]
            _s = 1814
        elseif _s == 1814 then
            O1 = Y1
            J = I1
            _s = 996
        elseif _s == 1494 then
            Y1 = O1[_U.fn47(_U.fn36(8293))]
            _s = 565
        elseif _s == 565 then
            if Y1 then _s = 1513 else _s = 1066 end
        elseif _s == 398 then
            I1 = J
            T1 = tonumber(B1[_U.fn47(_U.fn36(8823))])
            Y1 = T1
            if T1 then _s = 1057 else _s = 693 end
        elseif _s == 832 then
            if G1 then _s = 54 else _s = 395 end
        elseif _s == 1803 then
            R1 = J
            J1 = _U.fn157(_U.fn47(_U.fn36(8354)),_U.fn47(_U.fn36(8471)))
            H1 = type(J1)==_U.fn47(_U.fn36(8585))
            M1 = H1
            if H1 then _s = 1681 else _s = 455 end
        elseif _s == 1359 then
            _s = 317
        elseif _s == 576 then
            J = H1
            B1 = R1
            O1 = 1
            Y1 = O1<0
            G1 = 1-O1
            _s = 231
        elseif _s == 985 then
            R1 = 0
            _s = 576
        elseif _s == 1513 then
            I1 = _U.fn47(_U.fn36(8323))
            _U.u_D134[I1] = (_U.u_D134[_U.fn47(_U.fn36(8323))]+1)
            _U.u_D133(_U.fn47(_U.fn36(8661)))
            _s = 1066
        elseif _s == 1066 then
            J = task[_U.fn47(_U.fn36(8841))]
            J(1)
            _s = 1124
        elseif _s == 1057 then
            J = I1
            G1 = (Y1<=0)
            _s = 832
        elseif _s == 693 then
            Y1 = 0
            _s = 1057
        elseif _s == 54 then
            K = true
            _s = 766
        elseif _s == 395 then
            _s = 1914
        elseif _s == 1681 then
            G1 = J
            Y1 = tonumber(J1[_U.fn47(_U.fn36(8438))])
            B1 = Y1
            if Y1 then _s = 378 else _s = 1943 end
        elseif _s == 455 then
            J = R1
            if M1 then _s = 716 else _s = 1224 end
        elseif _s == 231 then
            G1 = G1+O1
            if (Y1 and (G1>=B1)) or (not Y1 and (G1<=B1)) then _s = 160 else _s = 1965 end
        elseif _s == 378 then
            M1 = (B1>0)
            _s = 455
        elseif _s == 1943 then
            B1 = 0
            _s = 378
        elseif _s == 716 then
            H1 = _U.fn47(_U.fn36(8323))
            _U.u_D134[H1] = (_U.u_D134[_U.fn47(_U.fn36(8323))]+J1[_U.fn47(_U.fn36(8438))])
            _U.u_D133(_U.fn47(_U.fn36(8316)))
            _s = 1484
        elseif _s == 1224 then
            _U.u_D184 = (os[_U.fn47(_U.fn36(8826))]()+600)
            _s = 1484
        elseif _s == 160 then
            H1 = G1
            T1 = _U.fn47(_U.fn36(8221))
            A1 = tostring(K[_U.fn47(_U.fn36(8794))])
            _1 = J
            S1 = _U.fn47(_U.fn36(8642))..H1
            I1 = T1..C1
            N1 = J1[H1]
            A1 = N1
            T1 = J
            if N1 then _s = 1928 else _s = 76 end
        elseif _s == 1965 then
            if _U.u_D130[_U.fn47(_U.fn36(8664))] then _s = 102 else _s = 303 end
        elseif _s == 1484 then
            _s = 1359
        elseif _s == 1928 then
            J = _1
            S1 = not A1
            C1 = S1
            if S1 then _s = 301 else _s = 18 end
        elseif _s == 76 then
            A1 = J1[tostring(H1)]
            _s = 1928
        elseif _s == 102 then
            H1 = _U.u_D17
            G1 = _U.fn47(_U.fn36(8561))
            O1 = J
            Y1 = _U.u_D17[_U.fn47(_U.fn36(8561))]
            B1 = Y1
            if Y1 then _s = 1176 else _s = 1262 end
        elseif _s == 303 then
            G = {}
            _s = nil
        elseif _s == 301 then
            A1 = J
            _1 = not _U.u_D183[I1]
            S1 = _1
            if _1 then _s = 478 else _s = 1893 end
        elseif _s == 18 then
            J = T1
            if C1 then _s = 1112 else _s = 321 end
        elseif _s == 1176 then
            J = O1
            H1[G1] = B1
            Y1 = J
            G1 = J
            H1 = _U.u_D17[_U.fn47(_U.fn36(8561))]
            I1 = type(_U.u_D121[_U.fn47(_U.fn36(8664))])==_U.fn47(_U.fn36(8585))
            O1 = I1
            if I1 then _s = 1437 else _s = 1764 end
        elseif _s == 1262 then
            B1 = {}
            _s = 1176
        elseif _s == 478 then
            S1 = _U.fn154(_U.fn47(_U.fn36(8743)))
            _s = 1893
        elseif _s == 1893 then
            C1 = S1
            _s = 18
        elseif _s == 1112 then
            _U.u_D183[I1] = true
            S1 = J
            T1 = _U.fn157(_U.fn47(_U.fn36(8743)),H1)
            A1 = type(T1)==_U.fn47(_U.fn36(8585))
            C1 = A1
            if A1 then _s = 1904 else _s = 1612 end
        elseif _s == 321 then
            _s = 231
        elseif _s == 1437 then
            C1 = J
            T1 = _U.u_D121[_U.fn47(_U.fn36(8664))][_U.fn47(_U.fn36(8795))]
            I1 = T1
            if T1 then _s = 1646 else _s = 1370 end
        elseif _s == 1764 then
            B1 = O1
            if O1 then _s = 819 else _s = 520 end
        elseif _s == 1904 then
            C1 = T1[_U.fn47(_U.fn36(8293))]
            _s = 1612
        elseif _s == 1612 then
            J = S1
            if C1 then _s = 846 else _s = 70 end
        elseif _s == 1646 then
            O1 = I1
            _s = 1764
        elseif _s == 1370 then
            I1 = _U.u_D121[_U.fn47(_U.fn36(8664))]
            _s = 1646
        elseif _s == 819 then
            J = G1
            C1 = {pairs(B1)}
            I1 = C1[3]
            Y1 = C1[2]
            O1 = C1[1]
            _s = 477
        elseif _s == 520 then
            B1 = {}
            _s = 819
        elseif _s == 846 then
            A1 = _U.fn47(_U.fn36(8323))
            _U.u_D134[A1] = (_U.u_D134[_U.fn47(_U.fn36(8323))]+1)
            _U.u_D133(_U.fn47(_U.fn36(8314)))
            _s = 70
        elseif _s == 70 then
            task[_U.fn47(_U.fn36(8841))](1)
            _s = 321
        elseif _s == 477 then
            I1,C1 = O1(Y1,I1)
            if I1 then _s = 1640 else _s = 1863 end
        elseif _s == 1640 then
            S1 = J
            A1 = type(C1)==_U.fn47(_U.fn36(8585))
            T1 = A1
            if A1 then _s = 1380 else _s = 1001 end
        elseif _s == 1863 then
            _s = 303
        elseif _s == 1380 then
            _1 = J
            N1 = type(C1[_U.fn47(_U.fn36(8431))])==_U.fn47(_U.fn36(8510))
            A1 = N1
            if N1 then _s = 796 else _s = 936 end
        elseif _s == 1001 then
            J = S1
            if T1 then _s = 1483 else _s = 450 end
        elseif _s == 796 then
            Q1 = J
            X1 = not C1[_U.fn47(_U.fn36(8727))]
            N1 = X1
            if X1 then _s = 260 else _s = 1040 end
        elseif _s == 936 then
            T1 = A1
            _s = 1001
        elseif _s == 1483 then
            S1 = _U.fn157(_U.fn47(_U.fn36(8619)),C1[_U.fn47(_U.fn36(8431))])
            A1 = _U.fn47
            T1 = C1[A1(_U.fn36(8431))]
            Q1 = J
            E1 = J
            W1 = type(S1)==_U.fn47(_U.fn36(8585))
            X1 = W1
            if W1 then _s = 1389 else _s = 314 end
        elseif _s == 450 then
            _s = 477
        elseif _s == 260 then
            N1 = (H1[C1[_U.fn47(_U.fn36(8431))]]==nil)
            _s = 1040
        elseif _s == 1040 then
            A1 = N1
            _s = 936
        elseif _s == 1389 then
            L1 = J
            U1 = S1[_U.fn47(_U.fn36(8583))]
            W1 = U1
            if U1 then _s = 1631 else _s = 1407 end
        elseif _s == 314 then
            N1 = X1
            if X1 then _s = 1063 else _s = 1506 end
        elseif _s == 1631 then
            X1 = W1
            _s = 314
        elseif _s == 1407 then
            P1 = J
            Z1 = S1[_U.fn47(_U.fn36(8228))]
            U1 = Z1
            if Z1 then _s = 507 else _s = 1082 end
        elseif _s == 1063 then
            H1[T1] = A1(N1)
            J = Q1
            A1 = J
            _1 = S1==_U.fn47(_U.fn36(8469))
            T1 = _1
            if _1 then _s = 1799 else _s = 964 end
        elseif _s == 1506 then
            N1 = S1
            _s = 1063
        elseif _s == 507 then
            W1 = U1
            _s = 1631
        elseif _s == 1082 then
            V1 = J
            D1[1] = S1[_U.fn47(_U.fn36(8348))]
            Z1 = D1[1]
            if D1[1] then _s = 1684 else _s = 1267 end
        elseif _s == 1799 then
            J = A1
            if T1 then _s = 862 else _s = 213 end
        elseif _s == 964 then
            N1 = J
            Q1 = type(S1)==_U.fn47(_U.fn36(8585))
            _1 = Q1
            if Q1 then _s = 420 else _s = 99 end
        elseif _s == 1684 then
            U1 = Z1
            _s = 507
        elseif _s == 1267 then
            Z1 = S1[_U.fn47(_U.fn36(8293))]
            _s = 1684
        elseif _s == 862 then
            _1 = _U.fn47(_U.fn36(8664))
            _U.u_D134[_1] = (_U.u_D134[_U.fn47(_U.fn36(8664))]+1)
            Q1 = _U.fn47(_U.fn36(8648))
            X1 = C1[_U.fn47(_U.fn36(8431))]
            _U.fn47(_U.fn36(8331))
            _U.u_D133((Q1..N1))
            _s = 213
        elseif _s == 213 then
            task[_U.fn47(_U.fn36(8841))]((-388074+388076.5))
            _s = 450
        elseif _s == 420 then
            _1 = S1[_U.fn47(_U.fn36(8293))]
            _s = 99
        elseif _s == 99 then
            T1 = _1
            _s = 1799
        else
            _s = nil
        end
    end
    if G then return table.unpack(G) end
end

function _F.fn_84()
    local B1, C, G, G1, H1, J, J1, K, M1, O1, R1, S, T, Y1, _
    S = _U.u_D180()
    G = S
    if not (S) then
        S = J
        T = not _U.u_D130[_U.fn47(_U.fn36(8455))]
        C = T
        if not (T) then
            C = not _U.u_D130[_U.fn47(_U.fn36(8534))]
        end
        J = S
        G = C
    end
    if G then
        return
    else
        C = _U.u_D121[_U.fn47(_U.fn36(8774))]
        G = C
        if C then
            S = J
            T = _U.u_D121[_U.fn47(_U.fn36(8774))][_U.fn47(_U.fn36(8477))]
            C = T
            if T then
                C = _U.u_D121[_U.fn47(_U.fn36(8774))][_U.fn47(_U.fn36(8477))][_U.u_D182]
            end
            G = C
            J = S
        end
        C = G
        T = J
        S = C
        if C then
            S = tonumber(C[_U.fn47(_U.fn36(8380))])
        end
        J = T
        G = S
        if not (S) then
            G = 600
        end
        S = G
        T = S<=0
        G = T
        if not (T) then
            J1 = J
            K = _U.u_D127()
            H1 = tonumber(_U.u_D130[_U.fn47(_U.fn36(8276))])
            M1 = H1
            if not (H1) then
                M1 = 0
            end
            G = (K<(S+M1))
        end
        if G then
            return
        else
            G = _U.fn157(_U.fn47(_U.fn36(8547)),_U.u_D182,_U.fn47(_U.fn36(8481)))
            T = G
            _ = type(T)==_U.fn47(_U.fn36(8585))
            G = _
            if _ then
                G = T[_U.fn47(_U.fn36(8293))]
            end
            if G then
                J = _U.u_D134
                G = _U.fn47
                _ = G(_U.fn36(8490))
                G = _U.u_D134[_U.fn47(_U.fn36(8490))]+1
                J[_] = G
                K = J
                M1 = type(T[_U.fn47(_U.fn36(8678))])==_U.fn47(_U.fn36(8585))
                _ = M1
                if M1 then
                    J1 = J
                    R1 = type(T[_U.fn47(_U.fn36(8678))][1])==_U.fn47(_U.fn36(8585))
                    M1 = R1
                    if R1 then
                        M1 = T[_U.fn47(_U.fn36(8678))][1]
                    end
                    _ = M1
                end
                G = _
                if not (_) then
                    G = T
                end
                J = _U.u_D133
                _ = G
                B1 = J
                J1 = _U.fn47(_U.fn36(8696))
                M1 = _U.u_D128
                G1 = _[_U.fn47(_U.fn36(8707))]
                H1 = G1
                if not (G1) then
                    O1 = J
                    Y1 = _[_U.fn47(_U.fn36(8447))]
                    G1 = Y1
                    if not (Y1) then
                        G1 = _[_U.fn47(_U.fn36(8473))]
                    end
                    H1 = G1
                end
                M1(H1)
                G = B1((J1..R1))
            else
                G = M.type
                _ = G(T)
                G = _U.fn47
                if _==G(_U.fn36(8585)) then
                    M1 = _U.fn47(_U.fn36(8696))
                    tostring(T[_U.fn47(_U.fn36(8348))])
                    G = _U.u_D133((M1..J1))
                    G = M.task
                    G = G[_U.fn47(_U.fn36(8841))](10)
                end
            end
            return
        end
    end
end

function _F.fn_85()
    local C, G, J
    G = _U.u_D14
    C = G[_U.fn47(_U.fn36(8694))]
    J = not C
    if J then
        G = nil
        return J,G,nil
    else
        G = _U.fn47
        J = C:FindFirstChild(G(_U.fn36(8413)))
        return C:FindFirstChildOfClass(_U.fn47(_U.fn36(8241)))
    end
end

function _F.fn_86(arg1)
    local C, G, J1, K, T, _
    _ = {_U.u_D182()}
    T = _[3]
    C = arg1
    G = _[1]
    if T then
        G = _U.fn47(_U.fn36(8346))
        J1 = tonumber(C)
        K = J1
        if not (J1) then
            K = 16
        end
        T[G] = K
    end
end

function _F.fn_87(arg1)
    local C, G, J1, K, T, _
    _ = {_U.u_D182()}
    G = _[1]
    C = arg1
    T = _[3]
    if T then
        G = _U.fn47(_U.fn36(8703))
        T[G] = true
        G = _U.fn47(_U.fn36(8264))
        J1 = tonumber(C)
        K = J1
        if not (J1) then
            K = 50
        end
        T[G] = K
    end
end

function _F.fn_88()
    local C, G, K, M1, S, T, _
    if _U.u_D186 then
        return
    else
        T = {_U.u_D182()}
        G = T[1]
        C = T[2]
        S = T[3]
        _ = not C
        G = _
        if not (_) then
            G = not S
        end
        if G then
            return
        else
            G = _U.fn47(_U.fn36(8570))
            S[G] = true
            G = M.Instance
            G = G[_U.fn47(_U.fn36(8599))](_U.fn47(_U.fn36(8436)))
            _U.u_D188 = G
            K = _U.fn47(_U.fn36(8603))
            _U.u_D188[K] = Vector3[_U.fn47(_U.fn36(8599))](100000,100000,100000)
            K = _U.fn47(_U.fn36(8760))
            _U.u_D188[K] = C
            _U.u_D185 = Instance[_U.fn47(_U.fn36(8599))](_U.fn47(_U.fn36(8605)))
            M1 = _U.fn47(_U.fn36(8772))
            _U.u_D185[M1] = Vector3[_U.fn47(_U.fn36(8599))](100000,100000,100000)
            M1 = _U.fn47(_U.fn36(8434))
            _U.u_D185[M1] = 10000
            M1 = _U.fn47(_U.fn36(8760))
            _U.u_D185[M1] = C
            return
        end
    end
end

function _F.fn_89()
    local G, J, K, M1
    if _U.u_D186 then
        G = "Disconnect"
        J = _U.u_D186
        G = J[G]
        G = G(J)
        _U.u_D186 = J
    end
    G = _U.u_D188
    if G then
        G = _U.u_D188
        G:Destroy()
        G = nil
        _U.u_D188 = G
    end
    if _U.u_D185 then
        _U.u_D185:Destroy()
        _U.u_D185 = nil
    end
    M1 = {_U.u_D182()}
    K = M1[3]
    if K then
        M1 = _U.fn47(_U.fn36(8570))
        K[M1] = false
    end
end

function _F.fn_90()
    local C, G, H1, J, J1, M1, S, T, _
    J = _U.u_D191
    if J then
        G = "Disconnect"
        J = _U.u_D191
        G = J[G]
        G = G(J)
        _U.u_D191 = J
    end
    G = _U.u_D14[_U.fn47(_U.fn36(8694))]
    C = G
    if C then
        G = M.ipairs
        M1 = {G(C:GetDescendants())}
        _ = M1[3]
        S = M1[1]
        T = M1[2]
        while true do
            _,M1 = S(T,_)
            if not (_) then break end
            G = A()
            I[G] = M1
            M1 = G
            J1 = J
            H1 = I[M1]:IsA(_U.fn47(_U.fn36(8538)))
            G = H1
            if H1 then
                G = (I[M1][_U.fn47(_U.fn36(8296))]~=_U.fn47(_U.fn36(8413)))
            end
            J = J1
            if G then
                G = M.pcall
                G(function()
                    local C, G
                    G = _U.fn47
                    C = G(_U.fn36(8398))
                    G = true
                    _U.fn_90_M1[C] = G
                end)
            end
            M1 = N(M1)
        end
    end
end

function _F.fn_91()
    local G
    if _U.u_D191 then
        return
    else
        G = _U.u_D129(_U.u_W1[_U.fn47(_U.fn36(8275))]:Connect(function()
            local C, G, J, K, M1, S, T, _
            M1 = {_U.fn36(8514)}
            C = _G[_U.fn47(table.unpack(M1))]
            G = C
            if not (C) then
                M1 = _U.fn36
                G = not _U.u_D131[_U.fn47(M1(8506))]
            end
            if G then
                return
            else
                G = _U.u_D14
                C = G[_U.fn47(_U.fn36(8694))]
                if not C then
                    return
                else
                    G = "ipairs"
                    K = {M[G](C:GetDescendants())}
                    T = K[3]
                    G = K[1]
                    S = K[2]
                    _ = G
                    while true do
                        T,M1 = _(S,T)
                        if not (T) then break end
                        J = A()
                        I[J] = M1
                        M1 = J
                        if I[M1]:IsA(_U.fn47(_U.fn36(8538))) then
                            pcall(function()
                        local C, G
                        G = _U.fn47
                        C = G(_U.fn36(8398))
                        G = false
                        _U.fn_6_M1[C] = G
                    end)
                        end
                        M1 = N(M1)
                    end
                    return
                end
            end
        end))
        _U.u_D191 = G
        return
    end
end

function _F.fn_92(arg1)
    local G, S
    if arg1 then
        G = _U.fn47
        S = G(_U.fn36(8557))
        G = 147244-147242
        _U.u_P1[S] = G
        G = _U.fn47
        S = G(_U.fn36(8784))
        G = 1599933144%12697882
        _U.u_P1[S] = G
        G = _U.fn47
        S = G(_U.fn36(8326))
        G = false
        _U.u_P1[S] = G
        G = _U.fn47
        S = G(_U.fn36(8789))
        G = Color3[_U.fn47(_U.fn36(8416))]
        _U.u_P1[S] = G(178,178,178)
        G = _U.fn47
        S = G(_U.fn36(8700))
        G = Color3[_U.fn47(_U.fn36(8416))]
        _U.u_P1[S] = G(178,178,178)
    else
        G = _U.fn47
        S = G(_U.fn36(8557))
        G = 380934-380933
        _U.u_P1[S] = G
        G = _U.fn47
        S = G(_U.fn36(8784))
        G = -71986- -72000
        _U.u_P1[S] = G
        G = _U.fn47
        S = G(_U.fn36(8326))
        G = true
        _U.u_P1[S] = G
        G = _U.fn47
        S = G(_U.fn36(8789))
        G = Color3[_U.fn47(_U.fn36(8416))]
        _U.u_P1[S] = G(70,70,70)
        G = _U.fn47
        S = G(_U.fn36(8700))
        G = Color3[_U.fn47(_U.fn36(8416))]
        _U.u_P1[S] = G(128,128,128)
    end
end

function _F.fn_93(arg1)
    local G, S
    if arg1 then
        G = _U.fn47
        S = G(_U.fn36(8874))
        G = 654515222%17197769
        _U.u_P1[S] = G
        G = _U.fn47
        S = G(_U.fn36(8582))
        G = -729557- -729557
        _U.u_P1[S] = G
    else
        G = _U.fn47
        S = G(_U.fn36(8874))
        G = 1045745+-945745
        _U.u_P1[S] = G
        G = _U.fn47
        S = G(_U.fn36(8582))
        G = -619372+619372
        _U.u_P1[S] = G
    end
end

function _F.fn_94(arg1)
    local C, G, K, S, T
    C = arg1
    G = M.workspace
    S = G[_U.fn47(_U.fn36(8767))]
    if S then
        G = _U.fn47(_U.fn36(8213))
        K = tonumber(C)
        T = K
        if not (K) then
            T = 70
        end
        S[G] = T
    end
end

function _F.fn_95(arg1)
    local C, G, S
    C = A()
    I[C] = arg1
    S = not I[C]
    G = S
    if not (S) then
        G = (I[C]==_U.fn47(_U.fn36(8395)))
    end
    if G then
        return
    else
        G = "pcall"
        G = M[G](function()
            local G, J
            G = _U.u_D11[_U.fn47(_U.fn36(8688))]
            if G==Enum[_U.fn47(_U.fn36(8688))][_U.fn47(_U.fn36(8304))] then
                G = _U.u_D11[_U.fn47(_U.fn36(8805))]
                J = G[_U.fn47(_U.fn36(8591))]
                G = "SendAsync"
                G = J[G]
                G = G(J,_U.fn_95_C)
            else
                J = _U.u_D14
                G = "Chat"
                G = J[G]
                G = G(J,_U.fn_95_C)
            end
        end)
        return
    end
end

function _F.fn_96()
    local G
    if _U.u_D198 then
        return
    else
        G = M.task
        G = G[_U.fn47(_U.fn36(8701))](function()
            local C, G, J, T
            while true do
                C = _U.u_D131[_U.fn47(_U.fn36(8422))]
                G = C
                if C then
                    G = _U.fn22()
                end
                if not (G) then break end
                T = _U.fn47(_U.fn36(8651))
                tostring(_U.u_D131[_U.fn47(_U.fn36(8298))])
                G = _U.u_D196((T.._))
                G = M.task
                J = G[_U.fn47(_U.fn36(8841))]
                G = J(_U.u_D131[_U.fn47(_U.fn36(8214))])
            end
            _U.u_D198 = J
        end)
        _U.u_D198 = G
        return
    end
end

function _F.fn_97()
    local C, G, J
    G = _U.fn47
    C = G(_U.fn36(8422))
    G = false
    _U.u_D131[C] = G
    if _U.u_D198 then
        G = "pcall"
        J = M[G]
        G = J(task[_U.fn47(_U.fn36(8528))],_U.u_D198)
        _U.u_D198 = J
    end
end

function _F.fn_98()
    local G
    if _U.u_D1101 then
        return
    else
        G = M.task
        G = G[_U.fn47(_U.fn36(8701))](function()
            local C, G, J
            while true do
                C = _U.u_D131[_U.fn47(_U.fn36(8515))]
                G = C
                if C then
                    G = _U.fn22()
                end
                if not (G) then break end
                G = "pcall"
                G = M[G](function()
            local C, G, J, J1, K, M1, R1, S, T, _
            G = "game"
            J = M[G]
            G = "GetService"
            G = J[G]
            G = G(J,_U.fn47(_U.fn36(8560)))
            C = G:FindFirstChild(_U.fn47(_U.fn36(8523)))
            G = C
            if C then
                G = C:FindFirstChild(_U.fn47(_U.fn36(8242)))
            end
            S = G
            G = S
            if S then
                G = S:FindFirstChild(_U.fn47(_U.fn36(8653)))
            end
            T = G
            G = T
            if T then
                G = T:FindFirstChildOfClass(_U.fn47(_U.fn36(8451)))
            end
            _ = G
            G = _
            if _ then
                G = _[_U.fn47(_U.fn36(8394))]
            end
            if G then
                G = M.string
                J = G[_U.fn47(_U.fn36(8444))]
                G = J(_[_U.fn47(_U.fn36(8777))])
                K = G
                M1 = K:find(_U.fn47(_U.fn36(8537)))
                G = M1
                if not (M1) then
                    J1 = J
                    R1 = K:find(_U.fn47(_U.fn36(8225)))
                    M1 = R1
                    if not (R1) then
                        M1 = K:find(_U.fn47(_U.fn36(8382)))
                    end
                    G = M1
                end
                if G then
                    G = M.task
                    G = G[_U.fn47(_U.fn36(8841))](1)
                    G = "pcall"
                    G = M[G](function()
                local G, J
                J = _U.u_Z1
                G = "Teleport"
                G = J[G]
                G = G(J,game[_U.fn47(_U.fn36(8865))],_U.u_D14)
            end)
                end
            end
        end)
                G = M.task
                J = G[_U.fn47(_U.fn36(8841))]
                G = J(2)
            end
        end)
        _U.u_D1101 = G
        return
    end
end

function _F.fn_99()
    local C, G, J
    G = _U.fn47
    C = G(_U.fn36(8515))
    G = false
    _U.u_D131[C] = G
    if _U.u_D1101 then
        G = "pcall"
        J = M[G]
        G = J(task[_U.fn47(_U.fn36(8528))],_U.u_D1101)
        _U.u_D1101 = J
    end
end

function _F.fn_100()
    local C, G, J
    if _U.u_D1104 then
        J = _U.u_D1104
        G = "Disconnect"
        G = J[G]
        G = G(J)
        _U.u_D1104 = J
    end
    G = M.game
    C = G:GetService(_U.fn47(_U.fn36(8560)))
    G = "FindFirstChild"
    G = C[G]
    G = G(C,_U.fn47(_U.fn36(8618)))
    C = G
    if C then
        G = "Destroy"
        G = C[G]
        G = G(C)
    end
end

function _F.fn_101()
    local C, G, J, S, T
    G = _U.u_D1103()
    G = M.Instance
    J = G[_U.fn47(_U.fn36(8599))]
    S = {_U.fn47(_U.fn36(8368))}
    C = A()
    G = J(table.unpack(S))
    I[C] = G
    J = I[C]
    G = _U.fn47
    S = G(_U.fn36(8296))
    G = _U.fn47
    T = G(_U.fn36(8618))
    G = "pcall"
    J[S] = T
    G = M[G](function()
        local C, G
        G = _U.fn47
        C = G(_U.fn36(8760))
        G = M.game
        _U.fn_101_C[C] = G:GetService(_U.fn47(_U.fn36(8560)))
    end)
    S = _U.u_W1[_U.fn47(_U.fn36(8297))]
    N(C)
    G = _U.u_D129(S:Connect(_F.fn_163))
    _U.u_D1104 = G
end

function _F.fn_102()
    local G, S, T
    G = M._G
    if G[_U.fn47(_U.fn36(8514))] then
        return
    else
        G = _U.u_D131[_U.fn47(_U.fn36(8621))]
        if not G then
            return
        else
            T = {_U.u_D182()}
            G = T[1]
            S = T[3]
            if S then
                G = Enum[_U.fn47(_U.fn36(8345))][_U.fn47(_U.fn36(8869))]
                S:ChangeState(G)
            end
            return
        end
    end
end

function _F.antiAfk()
    local G
    G = M._G
    if G[_U.fn47(_U.fn36(8514))] then
        return
    else
        G = _U.u_D130
        if G[_U.fn47(_U.fn36(8798))] then
            G = "pcall"
            G = M[G](function()
                local G, J
                J = _U.u_D12
                G = "CaptureController"
                G = J[G]
                G = G(J)
                J = _U.u_D12
                G = "ClickButton2"
                G = J[G]
                G = G(J,Vector2[_U.fn47(_U.fn36(8599))]())
            end)
        end
        return
    end
end

function _F.fn_104()
    local G
    G = M.task
    G = G[_U.fn47(_U.fn36(8841))](1)
    G = M._G
    if G[_U.fn47(_U.fn36(8514))] then
        return
    else
        G = _U.u_D183(_U.u_D131[_U.fn47(_U.fn36(8816))])
        G = _U.u_D184(_U.u_D131[_U.fn47(_U.fn36(8494))])
        G = _U.u_D195(_U.u_D131[_U.fn47(_U.fn36(8740))])
        G = _U.u_D131
        if G[_U.fn47(_U.fn36(8801))] then
            G = _U.u_D193(true)
        end
        G = _U.u_D131
        if G[_U.fn47(_U.fn36(8371))] then
            G = _U.u_D194(true)
        end
        G = _U.u_D131
        if G[_U.fn47(_U.fn36(8299))] then
            G = _U.u_D189()
            G = M.task
            G = G[_U.fn47(_U.fn36(8841))](0.3)
            G = _U.u_D187()
        end
        G = _U.u_D131
        if G[_U.fn47(_U.fn36(8506))] then
            G = _U.u_D192()
            G = M.task
            G = G[_U.fn47(_U.fn36(8841))](0.3)
            G = _U.u_D190()
        end
        return
    end
end

function _F.fn_105()
    local G
    G = M._G
    if G[_U.fn47(_U.fn36(8247))] then
        G = M._G
        G = G[_U.fn47(_U.fn36(8247))]()
    end
end

function _F.fn_106()
    local C, G, J
    J = _U.u_E1
    G = "Notify"
    G = J[G]
    C = {[_U.fn47(_U.fn36(8589))]=_U.fn47(_U.fn36(8849));[_U.fn47(_U.fn36(8786))]=_U.fn47(_U.fn36(8858)),[_U.fn47(_U.fn36(8470))]=_U.fn47(_U.fn36(8249)),[_U.fn47(_U.fn36(8627))]=3}
    G = G(J,C)
end

function _F.copyToClipboard()
    local C, G, J
    G = "setclipboard"
    if M[G] then
        G = "pcall"
        G = M[G](setclipboard,_U.fn47(_U.fn36(8540)))
    end
    J = _U.u_E1
    G = "Notify"
    G = J[G]
    C = {[_U.fn47(_U.fn36(8589))]=_U.fn47(_U.fn36(8390)),[_U.fn47(_U.fn36(8786))]=_U.fn47(_U.fn36(8876));[_U.fn47(_U.fn36(8470))]=_U.fn47(_U.fn36(8725)),[_U.fn47(_U.fn36(8627))]=3}
    G = G(J,C)
end

function _F.fn_108(arg1)
    local C, G, S
    C = arg1
    G = _U.fn47
    S = G(_U.fn36(8455))
    G = C
    _U.u_D130[S] = G
    if not C then
        G = _U.fn47
        S = G(_U.fn36(8472))
        G = _U.fn47
        _U.u_D134[S] = G(_U.fn36(8630))
    end
end

function _F.fn_109(arg1)
    local G, S
    G = _U.fn47
    S = G(_U.fn36(8337))
    G = arg1
    _U.u_D130[S] = G
end

function _F.fn_110(arg1)
    local G, S
    G = _U.fn47
    S = G(_U.fn36(8405))
    G = arg1
    _U.u_D130[S] = G
end

function _F.fn_111(arg1)
    local G, S
    G = _U.fn47
    S = G(_U.fn36(8492))
    G = arg1
    _U.u_D130[S] = G
end

function _F.fn_112(arg1)
    local G, S
    G = _U.fn47
    S = G(_U.fn36(8369))
    G = arg1
    _U.u_D130[S] = G
end

function _F.fn_113(arg1)
    local G, S
    G = _U.fn47
    S = G(_U.fn36(8420))
    G = arg1
    _U.u_D130[S] = G
end

function _F.fn_114(arg1)
    local G, S
    G = _U.fn47
    S = G(_U.fn36(8329))
    G = arg1
    _U.u_D130[S] = G
end

function _F.fn_115(arg1)
    local G, S
    G = _U.fn47
    S = G(_U.fn36(8463))
    G = arg1
    _U.u_D130[S] = G
end

function _F.fn_116(arg1)
    local G, S
    G = _U.fn47
    S = G(_U.fn36(8798))
    G = arg1
    _U.u_D130[S] = G
end

function _F.fn_117(arg1)
    local G, S
    G = _U.fn47
    S = G(_U.fn36(8323))
    G = arg1
    _U.u_D130[S] = G
end

function _F.fn_118(arg1)
    local G, S
    G = _U.fn47
    S = G(_U.fn36(8664))
    G = arg1
    _U.u_D130[S] = G
end

function _F.fn_119(arg1)
    local G, S
    G = _U.fn47
    S = G(_U.fn36(8534))
    G = arg1
    _U.u_D130[S] = G
end

function _F.fn_120(arg1)
    local G, S
    G = _U.fn47
    S = G(_U.fn36(8276))
    G = arg1
    _U.u_D130[S] = G
end

function _F.fn_121(arg1)
    local C, G, S
    C = arg1
    G = _U.fn47
    S = G(_U.fn36(8816))
    G = C
    _U.u_D131[S] = G
    G = _U.u_D183(C)
end

function _F.fn_122(arg1)
    local C, G, S
    C = arg1
    G = _U.fn47
    S = G(_U.fn36(8494))
    G = C
    _U.u_D131[S] = G
    G = _U.u_D184(C)
end

function _F.fn_123(arg1)
    local C, G, S
    C = arg1
    G = _U.fn47
    S = G(_U.fn36(8299))
    G = C
    _U.u_D131[S] = G
    if C then
        G = _U.u_D187()
    else
        G = _U.u_D189()
    end
end

function _F.fn_124(arg1)
    local G, S
    G = _U.fn47
    S = G(_U.fn36(8466))
    G = arg1
    _U.u_D131[S] = G
end

function _F.fn_125(arg1)
    local C, G, S
    G = _U.fn47
    C = arg1
    S = G(_U.fn36(8506))
    G = C
    _U.u_D131[S] = G
    if C then
        G = _U.u_D190()
    else
        G = _U.u_D192()
    end
end

function _F.fn_126(arg1)
    local G, S
    G = _U.fn47
    S = G(_U.fn36(8621))
    G = arg1
    _U.u_D131[S] = G
end

function _F.fn_127()
    local G
    G = _U.u_D183(_U.u_D131[_U.fn47(_U.fn36(8816))])
    G = _U.u_D184(_U.u_D131[_U.fn47(_U.fn36(8494))])
end

function _F.fn_128()
    local C, G, J
    G = _U.u_D14
    J = G[_U.fn47(_U.fn36(8694))]
    C = A()
    I[C] = J
    if I[C] then
        G = "pcall"
        G = M[G](function()
            local G, J
            J = _U.fn_128_C
            G = "BreakJoints"
            G = J[G]
            G = G(J)
        end)
    end
    N(C)
end

function _F.copyToClipboard_2()
    local G
    G = "setclipboard"
    if M[G] then
        G = "pcall"
        G = M[G](setclipboard,tostring(_U.u_D14[_U.fn47(_U.fn36(8417))]))
    end
end

function _F.fn_130(arg1)
    local C, G, S
    C = arg1
    G = _U.fn47
    S = G(_U.fn36(8801))
    G = C
    _U.u_D131[S] = G
    G = _U.u_D193(C)
end

function _F.fn_131(arg1)
    local C, G, S
    C = arg1
    G = _U.fn47
    S = G(_U.fn36(8371))
    G = C
    _U.u_D131[S] = G
    G = _U.u_D194(C)
end

function _F.fn_132(arg1)
    local C, G, S
    C = arg1
    G = _U.fn47
    S = G(_U.fn36(8740))
    G = C
    _U.u_D131[S] = G
    G = _U.u_D195(C)
end

function _F.fn_133(arg1)
    local C, G, S
    C = arg1
    G = _U.fn47
    S = G(_U.fn36(8837))
    G = C
    _U.u_D131[S] = G
    if C then
        G = _U.u_D1105()
    else
        G = _U.u_D1103()
    end
end

function _F.fn_134()
    local C, G, S, T
    S = {_U.u_D182()}
    C = S[2]
    G = S[1]
    if C then
        G = _U.fn47
        T = G(_U.fn36(8287))
        G = C[_U.fn47(_U.fn36(8787))]
        _U.u_D131[T] = G
    end
end

function _F.fn_135()
    local C, G, S
    G = _U.u_D131[_U.fn47(_U.fn36(8287))]
    if not G then
        return
    else
        S = {_U.u_D182()}
        C = S[2]
        G = S[1]
        if C then
            G = _U.fn47(_U.fn36(8787))
            C[G] = _U.u_D131[_U.fn47(_U.fn36(8287))]
        end
        return
    end
end

function _F.fn_136()
    local G
end

function _F.fn_137()
    local C, G, H1, J, J1, K, M1, R1, S, T, _
    C = _U.u_D1119
    S = type(C)~=_U.fn47(_U.fn36(8510))
    G = S
    if not (S) then
        G = (C==_U.fn47(_U.fn36(8395)))
    end
    if G then
        return
    else
        S = {}
        _ = {C:gmatch(_U.fn47(_U.fn36(8866)))}
        J = _[1]
        G = _[2]
        T = _[3]
        K = G
        _ = J
        while true do
            T = _(K,T)
            if not (T) then break end
            table[_U.fn47(_U.fn36(8522))](S,tonumber(T))
        end
        _ = J
        K = #S~=3
        T = K
        if not (K) then
            M1 = J
            J1 = not S[1]
            K = J1
            if not (J1) then
                H1 = not S[2]
                R1 = J
                J1 = H1
                if not (H1) then
                    J1 = not S[3]
                end
                K = J1
            end
            T = K
        end
        if T then
            return
        else
            M1 = {_U.u_D182()}
            K = M1[2]
            if K then
                M1 = _U.fn47(_U.fn36(8787))
                K[M1] = CFrame[_U.fn47(_U.fn36(8599))](Vector3[_U.fn47(_U.fn36(8599))](S[1],S[2],S[3]))
            end
            return
        end
    end
end

function _F.fn_138()
    local C, G, J1, K, M1, R1, S, T, _
    G = "ipairs"
    C = {}
    _ = _U.u_X1
    M1 = _.GetPlayers
    _ = {M[G](M1(_))}
    G = _[1]
    S = _[2]
    T = _[3]
    _ = G
    while true do
        T,M1 = _(S,T)
        if not (T) then break end
        if M1~=_U.u_D14 then
            J1 = M1[_U.fn47(_U.fn36(8694))]
            R1 = J1
            if J1 then
                R1 = J1:FindFirstChild(_U.fn47(_U.fn36(8413)))
            end
            if R1 then
                table[_U.fn47(_U.fn36(8522))](C,R1)
            end
        end
    end
    if #C==0 then
        return
    else
        S = C[_U.u_D145:NextInteger(1,#C)]
        K = {_U.u_D182()}
        _ = K[2]
        if _ then
            K = _U.fn47(_U.fn36(8787))
            _[K] = (S[_U.fn47(_U.fn36(8787))]+Vector3[_U.fn47(_U.fn36(8599))](0,3,0))
        end
        return
    end
end

function _F.fn_139()
    local C, G, J, S, T
    S = {_U.u_D182()}
    C = S[2]
    G = S[1]
    if not C then
        return
    else
        G = "workspace"
        J = M[G]
        G = "FindFirstChildOfClass"
        G = J[G]
        G = G(J,_U.fn47(_U.fn36(8670)))
        T = G
        if T then
            G = _U.fn47(_U.fn36(8787))
            C[G] = (T[_U.fn47(_U.fn36(8787))]+Vector3[_U.fn47(_U.fn36(8599))](0,5,0))
        end
        return
    end
end

function _F.fn_140()
    local C, G
    G = _U.fn47
    C = G(_U.fn36(8801))
    G = false
    _U.u_D131[C] = G
    G = _U.fn47
    C = G(_U.fn36(8371))
    G = false
    _U.u_D131[C] = G
    G = _U.u_D193(false)
    G = _U.u_D194(false)
end

function _F.fn_141()
    local G
    G = "pcall"
    G = M[G](function()
        local G, J
        J = _U.u_Z1
        G = "Teleport"
        G = J[G]
        G = G(J,game[_U.fn47(_U.fn36(8865))],_U.u_D14)
    end)
end

function _F.fn_142()
    local G
    G = M.task
    G = G[_U.fn47(_U.fn36(8701))](_F.serverHop_2)
end

function _F.fn_143()
    local G
end

function _F.fn_144()
    local B1, C, G, H1, J1, M1, R1, S, T, _
    local _s = 611
    while _s do
        if _s == 611 then
            C = _U.u_D1120
            S = type(C)~=_U.fn47(_U.fn36(8510))
            G = S
            if S then _s = 1327 else _s = 797 end
        elseif _s == 1327 then
            if G then _s = 1964 else _s = 938 end
        elseif _s == 797 then
            G = (C==_U.fn47(_U.fn36(8395)))
            _s = 1327
        elseif _s == 1964 then
            G = {}
            _s = nil
        elseif _s == 938 then
            G = "ipairs"
            _ = _U.u_X1
            M1 = _.GetPlayers
            _ = {M[G](M1(_))}
            G = _[1]
            S = _[2]
            T = _[3]
            _ = G
            _s = 1351
        elseif _s == 1351 then
            T,M1 = _(S,T)
            if T then _s = 1857 else _s = 1694 end
        elseif _s == 1857 then
            R1 = string[_U.fn47(_U.fn36(8444))](M1[_U.fn47(_U.fn36(8296))])==string[_U.fn47(_U.fn36(8444))](C)
            J1 = R1
            if R1 then _s = 132 else _s = 585 end
        elseif _s == 1694 then
            G = {}
            _s = nil
        elseif _s == 132 then
            if J1 then _s = 1625 else _s = 804 end
        elseif _s == 585 then
            J1 = (tostring(M1[_U.fn47(_U.fn36(8417))])==C)
            _s = 132
        elseif _s == 1625 then
            R1 = M1[_U.fn47(_U.fn36(8694))]
            J1 = R1
            if R1 then _s = 34 else _s = 1583 end
        elseif _s == 804 then
            _s = 1351
        elseif _s == 34 then
            J1 = M1[_U.fn47(_U.fn36(8694))]:FindFirstChild(_U.fn47(_U.fn36(8413)))
            _s = 1583
        elseif _s == 1583 then
            if J1 then _s = 890 else _s = 951 end
        elseif _s == 890 then
            B1 = {_U.u_D182()}
            H1 = B1[2]
            if H1 then _s = 581 else _s = 617 end
        elseif _s == 951 then
            G = {}
            _s = nil
        elseif _s == 581 then
            B1 = _U.fn47(_U.fn36(8787))
            H1[B1] = (J1[_U.fn47(_U.fn36(8787))]+Vector3[_U.fn47(_U.fn36(8599))](0,3,0))
            _s = 617
        elseif _s == 617 then
            _s = 951
        else
            _s = nil
        end
    end
    if G then return table.unpack(G) end
end

function _F.copyToClipboard_3()
    local G
    G = "setclipboard"
    if M[G] then
        G = "pcall"
        G = M[G](setclipboard,tostring(game[_U.fn47(_U.fn36(8864))]))
    end
end

function _F.serverHop()
    local G
    G = "pcall"
    G = M[G](function()
        local G, J
        J = _U.u_Z1
        G = "TeleportToPlaceInstance"
        G = J[G]
        G = G(J,game[_U.fn47(_U.fn36(8865))],game[_U.fn47(_U.fn36(8864))],_U.u_D14)
    end)
end

function _F.fn_147()
    local G
    G = M.task
    G = G[_U.fn47(_U.fn36(8701))](_F.serverHop_3)
end

function _F.fn_148(arg1, arg2)
    local C, G, S
    S = A()
    C = A()
    I[C] = arg1
    I[S] = arg2
    G = I[C]
    if not G then
        return
    else
        G = "pcall"
        G = M[G](function()
            local G, J
            J = _U.fn_148_C
            G = "Set"
            G = J[G]
            G = G(J,{[_U.fn47(_U.fn36(8879))]=_U.fn_148_S})
        end)
        G = "pcall"
        N(S)
        N(C)
        G = M[G](function()
            local G, J
            G = "SetDesc"
            J = _U.fn_148_C
            G = J[G]
            G = G(J,_U.fn_148_S)
        end)
        return
    end
end

function _F.fn_149()
    local B1, C, G, G1, H1, J1, K, M1, O1, R1, S, T, Y1, _
    G = _U.u_D134
    if G[_U.fn47(_U.fn36(8381))] then
        G = _U.u_D134
        C = G[_U.fn47(_U.fn36(8381))]
        S = _U.u_D1122
        T = string[_U.fn47(_U.fn36(8255))]
        M1 = _U.fn47(_U.fn36(8535))
        J1 = _U.u_D1121
        R1 = C[_U.fn47(_U.fn36(8279))]
        K = R1
        if not (R1) then
            K = _U.fn47(_U.fn36(8592))
        end
        R1 = J1
        H1 = C[_U.fn47(_U.fn36(8792))]
        J1 = H1
        if not (H1) then
            J1 = _U.fn47(_U.fn36(8592))
        end
        H1 = R1
        B1 = C[_U.fn47(_U.fn36(8851))]
        R1 = B1
        if not (B1) then
            R1 = 0
        end
        G1 = H1
        O1 = C[_U.fn47(_U.fn36(8544))]
        B1 = O1
        if not (O1) then
            B1 = 0
        end
        H1 = B1*100
        G1 = G1
        O1 = C[_U.fn47(_U.fn36(8726))]
        B1 = O1
        if not (O1) then
            B1 = _U.fn47(_U.fn36(8592))
        end
        O1 = G1
        Y1 = C[_U.fn47(_U.fn36(8733))]
        G1 = Y1
        if not (Y1) then
            G1 = 0
        end
        G = O1(S,T(M1,K,J1,R1,H1,B1,G1))
    end
    G = _U.u_D134
    if G[_U.fn47(_U.fn36(8788))] then
        G = _U.u_D134
        C = G[_U.fn47(_U.fn36(8788))]
        S = _U.u_D1123
        T = string[_U.fn47(_U.fn36(8255))]
        M1 = _U.fn47(_U.fn36(8568))
        J1 = _U.u_D128(C[_U.fn47(_U.fn36(8728))])
        R1 = _U.u_D1121
        H1 = C[_U.fn47(_U.fn36(8341))]
        K = H1
        if not (H1) then
            K = _U.fn47(_U.fn36(8592))
        end
        B1 = R1
        G1 = C[_U.fn47(_U.fn36(8363))]
        H1 = G1
        if not (G1) then
            H1 = 0
        end
        R1 = H1*100
        B1 = B1
        G1 = C[_U.fn47(_U.fn36(8433))]
        H1 = G1
        if not (G1) then
            H1 = _U.fn47(_U.fn36(8592))
        end
        G = B1(S,T(M1,J1,K,R1,H1))
    end
    T = {string[_U.fn47(_U.fn36(8255))](_U.fn47(_U.fn36(8421)),tostring(_U.u_D134[_U.fn47(_U.fn36(8472))]),_U.u_D134[_U.fn47(_U.fn36(8385))],_U.u_D134[_U.fn47(_U.fn36(8212))],_U.u_D134[_U.fn47(_U.fn36(8263))],_U.u_D134[_U.fn47(_U.fn36(8572))],_U.u_D134[_U.fn47(_U.fn36(8521))],_U.u_D134[_U.fn47(_U.fn36(8490))])}
    G = _U.u_D1121(_U.u_D1124,table.unpack(T))
    C = _U.u_D1125
    S = string[_U.fn47(_U.fn36(8255))]
    M1 = _U.fn36
    K = _U.fn47(M1(8383))
    _ = game[_U.fn47(_U.fn36(8865))]
    H1 = _U.u_D1121
    B1 = game[_U.fn47(_U.fn36(8864))]
    R1 = B1
    if not (B1) then
        R1 = _U.fn47(_U.fn36(8395))
    end
    M1 = M1(R1):sub(1,8)
    G = H1(C,S(K,_,M1,#_U.u_X1:GetPlayers()))
    G = _U.u_D1121(_U.u_D1126,string[_U.fn47(_U.fn36(8255))](_U.fn47(_U.fn36(8418)),tostring(_U.u_D134[_U.fn47(_U.fn36(8472))]),tostring(_U.u_D134[_U.fn47(_U.fn36(8600))])))
end

function _F.fn_150()
    local C, G, J, K, M1, S, T, _
    G = "_G"
    J = M[G]
    G = _U.fn47
    C = G(_U.fn36(8514))
    G = true
    J[C] = G
    G = _U.fn47
    C = G(_U.fn36(8702))
    T = _U.u_D17
    _ = _U.u_D17[_U.fn47(_U.fn36(8702))]
    S = _
    if not (_) then
        S = 1
    end
    G = S+1
    T[C] = G
    G = "ipairs"
    _ = M[G]
    K = _U.u_D17[_U.fn47(_U.fn36(8542))]
    T = K
    if not (K) then
        K = {}
        T = K
    end
    _ = {_(T)}
    G = _[1]
    S = _[3]
    T = G
    C = _[2]
    while true do
        S,K = T(C,S)
        if not (S) then break end
        J = A()
        I[J] = K
        K = N(J)
        pcall(function()
            local G, J
            J = _U.fn_150_K
            G = "Disconnect"
            G = J[G]
            G = G(J)
        end)
    end
    S = _U.fn47(_U.fn36(8542))
    _U.u_D17[S] = {}
    M1 = _U.u_D132
    _ = M1
    K = ipairs
    if not (M1) then
        _ = {}
    end
    K = {K(_)}
    C = K[1]
    S = K[2]
    T = K[3]
    while true do
        T,K = C(S,T)
        if not (T) then break end
        J = A()
        I[J] = K
        pcall(function()
            local G, J
            J = _U.fn_150_K
            G = "Disconnect"
            G = J[G]
            G = G(J)
        end)
        K = N(J)
    end
    _U.u_D132 = {}
    pcall(_U.u_D189)
    pcall(_U.u_D192)
    pcall(_U.u_D199)
    pcall(_U.u_D1102)
    pcall(_U.u_D1103)
    pcall(function()
        local G
        G = _U.u_D193(false)
    end)
end

function _F.fn_154()
    local G, S
    S = _U.u_D111
    G = S
    if S then
        G = (_U.u_D111:FindFirstChild((_U.fn47(_U.fn36(8556))..C)))
    end
    return G
end

function _F.fn_155()
    local G, S
    S = _U.u_D111
    G = S
    if S then
        G = (_U.u_D111:FindFirstChild((_U.fn47(_U.fn36(8640))..C)))
    end
    return G
end

function _F.fn_156(...)
    local G, J, S, T
    S = {O(2,...)}
    G = _U.fn155((select(1, ...)))
    T = G
    J = not T
    if J then
        return J
    else
        G = "pcall"
        return M[G](T[_U.fn47(_U.fn36(8454))],T,table.unpack(S))
    end
end

function _F.invokePcall(...)
    local G, J, J1, K, M1, S, T, _
    S = {O(2,...)}
    T = A()
    G = _U.fn154((select(1, ...)))
    I[T] = G
    G = I[T]
    J = not G
    if J then
        G = _U.fn47
        return J,G(_U.fn36(8550))
    else
        G = M.table
        G = G[_U.fn47(_U.fn36(8799))](table.unpack(S))
        _ = A()
        I[_] = G
        G = _U.fn47
        K = G(_U.fn36(8845))
        G = false
        J = {[K]=G}
        K = A()
        I[K] = J
        G = M.task
        G = G[_U.fn47(_U.fn36(8701))](function()
            local C, G, J, K, M1, S, T, _
            G = "pcall"
            T = {M[G](function()
        local G
        return _U.fn_157_T:InvokeServer(table[_U.fn47(_U.fn36(8554))](_U.fn_157__,1,_U.fn_157__[_U.fn47(_U.fn36(8753))]))
    end)}
            J = _U.fn_157_K
            C = T[2]
            G = T[1]
            S = G
            G = _U.fn47
            T = G(_U.fn36(8278))
            _ = J
            K = S
            M1 = J
            if S then
                K = C
            end
            G = K
            if not (K) then
                G = {[_U.fn47(_U.fn36(8293))]=false,[_U.fn47(_U.fn36(8348))]=tostring(C)}
            end
            _[T] = G
            G = _U.fn47
            T = G(_U.fn36(8845))
            G = true
            _U.fn_157_K[T] = G
        end)
        G = M.os
        G = G[_U.fn47(_U.fn36(8826))]()
        M1 = G
        while true do
            J1 = not I[K][_U.fn47(_U.fn36(8845))]
            G = J1
            if J1 then
                G = ((os[_U.fn47(_U.fn36(8826))]()-M1)<12)
            end
            if not (G) then break end
            G = M.task
            G = G[_U.fn47(_U.fn36(8841))](0.1)
        end
        G = I[K][_U.fn47(_U.fn36(8845))]
        J = not G
        if J then
            G = _U.fn47
            return J,G(_U.fn36(8315))
        else
            G = I[K]
            return G[_U.fn47(_U.fn36(8278))]
        end
    end
end

function _F.fn_158(arg1)
    local C, G, J, K, S, T, _
    C = arg1
    J = not C
    if J then
        return J
    else
        G = "pcall"
        J = M[G]
        K = J
        _ = {J(require,C)}
        S = _[2]
        G = _[1]
        T = G
        _ = T
        if T then
            _ = S
        end
        G = _ or nil
        return G
    end
end

function _F.fn_165()
    local G, J
    G = "Disconnect"
    J = _U.fn157
    G = J[G]
    G = G(J)
end

function _F.fn_175()
    local G
end

function _F.fn_177(arg1)
    local B1, C, C1, G, G1, H1, I1, J, J1, K, M1, O1, R1, S, S1, T, Y1, _
    local _s = 1835
    while _s do
        if _s == 1835 then
            S = {}
            G = 1139273587
            C = arg1
            T = (G%5131863)
            _ = #C
            _s = 2
        elseif _s == 2 then
            if T<=_ then _s = 1218 else _s = 1392 end
        elseif _s == 1218 then
            G = M.string
            G = G.sub(C,T,T)
            K = G
            G = "z"
            J = K==G
            if J then _s = 1836 else _s = 496 end
        elseif _s == 1392 then
            G = {table.concat(S)}
            _s = nil
        elseif _s == 1836 then
            G = M.table
            J1 = {string.char(0,0,0,0)}
            G = G.insert(S,table.unpack(J1))
            G = 81756541%3028020
            T = (T+G)
            _s = 1087
        elseif _s == 496 then
            G = "match"
            G = K[G]
            G = G(K,"%s")
            if G then _s = 1647 else _s = 1709 end
        elseif _s == 1087 then
            _s = 2
        elseif _s == 1647 then
            G = T+1
            T = G
            _s = 1087
        elseif _s == 1709 then
            M1 = {}
            _s = 910
        elseif _s == 910 then
            B1 = J1<5
            H1 = J
            R1 = B1
            if B1 then _s = 554 else _s = 1940 end
        elseif _s == 554 then
            R1 = ((T+J1)<=_)
            _s = 1940
        elseif _s == 1940 then
            J = H1
            if R1 then _s = 1198 else _s = 500 end
        elseif _s == 1198 then
            H1 = string.sub(C,(T+J1),(T+J1))
            B1 = J
            G1 = H1=="z"
            R1 = G1
            if G1 then _s = 1816 else _s = 1452 end
        elseif _s == 500 then
            H1 = #M1
            O1 = 5
            Y1 = 1
            I1 = Y1<0
            G1 = (H1+1)-Y1
            _s = 1426
        elseif _s == 1816 then
            J = B1
            if R1 then _s = 668 else _s = 920 end
        elseif _s == 1452 then
            Y1 = H1==" "
            O1 = J
            G1 = Y1
            if Y1 then _s = 354 else _s = 1357 end
        elseif _s == 1426 then
            G1 = G1+Y1
            B1 = (I1 and (G1>=O1)) or (not I1 and (G1<=O1))
            if B1 then _s = 1917 else _s = 851 end
        elseif _s == 668 then
            _s = 500
        elseif _s == 920 then
            R1 = #M1+1
            M1[R1] = H1
            J1 = (J1+1)
            _s = 910
        elseif _s == 354 then
            R1 = G1
            _s = 1816
        elseif _s == 1357 then
            I1 = J
            C1 = H1=="\n"
            Y1 = C1
            if C1 then _s = 1320 else _s = 1182 end
        elseif _s == 1917 then
            C1 = #M1+1
            M1[C1] = "u"
            _s = 1426
        elseif _s == 851 then
            Y1 = 5
            I1 = 1
            C1 = I1<0
            O1 = 1-I1
            _s = 767
        elseif _s == 1320 then
            G1 = Y1
            _s = 354
        elseif _s == 1182 then
            Y1 = (H1=="\r")
            _s = 1320
        elseif _s == 767 then
            O1 = O1+I1
            if (C1 and (O1>=Y1)) or (not C1 and (O1<=Y1)) then _s = 265 else _s = 557 end
        elseif _s == 265 then
            B1 = (B1*85)+(string.byte(M1[O1])-33)
            _s = 767
        elseif _s == 557 then
            I1 = (3-((H1-1)-1))
            C1 = -1
            S1 = C1<0
            Y1 = 3-C1
            _s = 438
        elseif _s == 438 then
            Y1 = Y1+C1
            if (S1 and (Y1>=I1)) or (not S1 and (Y1<=I1)) then _s = 360 else _s = 1355 end
        elseif _s == 360 then
            table.insert(S,string.char(((math.floor((B1/(256^Y1))))%256)))
            _s = 438
        elseif _s == 1355 then
            T = (T+H1)
            _s = 1087
        else
            _s = nil
        end
    end
    if G then return table.unpack(G) end
end

function _F.fn_178(arg1)
    local B1, C1, G, G1, H1, I1, J1, K, M1, O1, R1, S, T, T1, Y1, _
    G = M.string
    G1 = {G.byte(arg1,1,8)}
    T = G1[3]
    G = G1[1]
    R1 = G1[8]
    J1 = G1[7]
    M1 = G1[6]
    H1 = G
    K = G1[5]
    S = G1[2]
    G = -485281
    _ = G1[4]
    B1 = (G+485282)
    G = 326555284%4186606
    G1 = (S%G)
    G = -539181+539182
    O1 = {T,_,K;M1;J1;R1}
    I1 = 6
    C1 = 1
    T1 = C1<0
    Y1 = G-C1
    while true do
        Y1 = Y1+C1
        G = Y1<=I1
        G = not T1 and G
        G = (T1 and (Y1>=I1)) or G
        if not (G) then break end
        G = G1*256
        G1 = (G+O1[Y1])
    end
    G = -110202+110329
    if H1>G then
        G = 206914-313005
        B1 = (G- -106090)
    end
    G = ((H1%128)*16)+(math.floor((S/16)))
    Y1 = G
    G = Y1==0
    if G then
        G = 475822-475822
        return G
    else
        G = ((G1/4503599627370500.0)+1)*B1
        return (G*(2^(Y1-1023)))
    end
end

function _F.fn_181()
    local A1, B1, C, C1, E1, G, G1, H1, I1, J, J1, K, L1, M1, N1, O1, Q1, R1, S, S1, T, T1, U1, W1, X1, Y1, Z1, _, _1
    G = game[_U.fn47(_U.fn36(8839))]
    C = (G==_U.fn47(_U.fn36(8635)))
    G = workspace[_U.fn47(_U.fn36(8839))]
    S = (G==_U.fn47(_U.fn36(8343)))
    G = M.typeof
    T = G(Enum[_U.fn47(_U.fn36(8378))][_U.fn47(_U.fn36(8674))])
    G = _U.fn47
    T = (T==G(_U.fn36(8407)))
    G = Enum[_U.fn47(_U.fn36(8378))][_U.fn47(_U.fn36(8674))][_U.fn47(_U.fn36(8571))]
    _ = (G==256)
    G = M.typeof
    K = G(game[_U.fn47(_U.fn36(8476))])
    G = _U.fn47
    K = (K==G(_U.fn36(8300)))
    G = M.typeof
    M1 = G(workspace[_U.fn47(_U.fn36(8476))])
    G = _U.fn47
    M1 = (M1==G(_U.fn36(8300)))
    G = "game"
    J = M[G]
    G = "GetService"
    G = J[G]
    G = G(J,_U.fn47(_U.fn36(8769)))
    J1 = G
    G = J1[_U.fn47(_U.fn36(8839))]
    R1 = (G==_U.fn47(_U.fn36(8769)))
    G = M.typeof
    H1 = G(J1[_U.fn47(_U.fn36(8297))])
    G = _U.fn47
    J = H1==G(_U.fn36(8300))
    G = "IsClient"
    H1 = J
    G = J1[G]
    G = G(J1)
    J = G~=J1:IsServer()
    G = M.Instance
    B1 = J
    G = G[_U.fn47(_U.fn36(8599))](_U.fn47(_U.fn36(8480)))
    G1 = G
    O1 = typeof(G1)==_U.fn47(_U.fn36(8853))
    G = O1
    if O1 then
        G = (G1[_U.fn47(_U.fn36(8839))]==_U.fn47(_U.fn36(8480)))
    end
    O1 = G
    G1:Destroy()
    G = M.workspace
    Y1 = G:GetFullName()
    G = _U.fn47
    J = Y1==G(_U.fn36(8343))
    G = M.CFrame
    Y1 = J
    J = G[_U.fn47(_U.fn36(8599))]
    G = J(1,2,3)
    I1 = G
    C1 = I1[_U.fn47(_U.fn36(8426))]==1
    G = C1
    if C1 then
        T1 = J
        S1 = I1[_U.fn47(_U.fn36(8486))]==2
        C1 = S1
        if S1 then
            C1 = (I1[_U.fn47(_U.fn36(8758))]==3)
        end
        G = C1
    end
    C1 = G
    G = M.workspace
    T1 = G[_U.fn47(_U.fn36(8505))]
    G = M.task
    G = G[_U.fn47(_U.fn36(8841))](0.1)
    G = M.workspace
    G = G[_U.fn47(_U.fn36(8505))]-T1
    A1 = (G>0)
    G = "pcall"
    J = M[G]
    Q1 = {J(function()
        local G, J
        G = "game"
        J = M[G]
        G = "GetService"
        G = J[G]
        G = G(J,_U.fn47(_U.fn36(8551)))
        return G:GenerateGUID(false)
    end)}
    G = Q1[1]
    N1 = G
    G = N1
    _1 = Q1[2]
    if N1 then
        L1 = type(_1)
        X1 = J
        Z1 = {_U.fn36(8510)}
        E1 = L1==_U.fn47(table.unpack(Z1))
        Q1 = E1
        if E1 then
            W1 = J
            L1 = #_1==36
            E1 = L1
            if L1 then
                U1 = _1:sub(9,9)
                Z1 = _U.fn47(_U.fn36(8215))
                E1 = (U1==Z1)
            end
            Q1 = E1
        end
        G = Q1
    end
    Q1 = G
    G = -469608
    X1 = {C;S;T,_;K;M1,R1,H1;B1;O1,Y1,C1,A1;Q1}
    J = G+469608
    G = "ipairs"
    E1 = J
    U1 = {M[G](X1)}
    W1 = U1[2]
    G = U1[1]
    L1 = U1[3]
    U1 = G
    while true do
        L1,Z1 = U1(W1,L1)
        if not (L1) then break end
        if Z1 then
            E1 = (E1+1)
        end
    end
    if E1<#X1 then
        _U.u__1 = true
    end
end

function _F.fn_184()
    local C, G, S, T
    G = "pcall"
    T = {M[G](_F.fn_45)}
    C = T[2]
    G = T[1]
    S = G
    G = S
    if S then
        G = (C==true)
    end
    return G
end

function _F.fn_185()
    local G, J
    G = _U.u_S1
    J = G+1
end

function _F.fn_32(arg1)
    local A1, C, C1, G, G1, H1, I1, J, J1, K, N1, O1, Q1, R1, S, S1, T, T1, Y1, _, _1
    local _s = 1600
    while _s do
        if _s == 1600 then
            C = arg1
            G = "ipairs"
            J = M[G]
            K = {J(_U.fn_70_M1)}
            S = K[2]
            G = K[1]
            _ = G
            T = K[3]
            _s = 1937
        elseif _s == 1937 then
            T,M1 = _(S,T)
            if T then _s = 1871 else _s = 1664 end
        elseif _s == 1871 then
            G1 = {ipairs(_U.fn_70_G1)}
            J1 = G1[1]
            H1 = G1[3]
            R1 = G1[2]
            _s = 770
        elseif _s == 1664 then
            G = {true}
            _s = nil
        elseif _s == 770 then
            H1,G1 = J1(R1,H1)
            if H1 then _s = 1808 else _s = 1864 end
        elseif _s == 1808 then
            Y1 = not _U.fn_70_T1()
            O1 = Y1
            if Y1 then _s = 586 else _s = 651 end
        elseif _s == 1864 then
            _s = 1937
        elseif _s == 586 then
            if O1 then _s = 95 else _s = 1548 end
        elseif _s == 651 then
            O1 = (_U.u_D126()>_U.fn_70__)
            _s = 586
        elseif _s == 95 then
            G = {J}
            _s = nil
        elseif _s == 1548 then
            _1 = {pcall(_U.u_D148,M1,_U.fn_70_K,_U.fn_70_R1,_U.fn_70_J1,{[_U.fn_70_C[_U.fn47(_U.fn36(8683))]]=_U.u_D152(C[_U.fn47(_U.fn36(8246))]),[_U.fn_70_C[_U.fn47(_U.fn36(8543))]]=G1[_U.fn47(_U.fn36(8660))]})}
            O1 = _1[1]
            Y1 = _1[2]
            J = _U.fn_70_I1+1
            C1 = J
            _U.fn_70_I1 = J
            I1 = O1
            if O1 then _s = 463 else _s = 812 end
        elseif _s == 463 then
            I1 = Y1
            _s = 812
        elseif _s == 812 then
            J = C1
            if I1 then _s = 363 else _s = 1113 end
        elseif _s == 363 then
            _1 = {_U.u_D149(Y1,_U.fn_70_C[_U.fn47(_U.fn36(8683))],_U.fn_70_C[_U.fn47(_U.fn36(8543))])}
            C1 = _1[1]
            T1 = _1[2]
            S1 = _U.fn47(_U.fn36(8503))
            A1 = _U.fn47(_U.fn36(8751))
            _1 = _U.fn47(_U.fn36(8487))
            I1 = C[_U.fn47(_U.fn36(8503))]+(C1*G1[_U.fn47(_U.fn36(8487))])
            N1 = C[_U.fn47(_U.fn36(8751))]+(T1*G1[_U.fn47(_U.fn36(8487))])
            Q1 = C[_U.fn47(_U.fn36(8487))]+G1[_U.fn47(_U.fn36(8487))]
            C[S1] = I1
            C[A1] = N1
            C[_1] = Q1
            _s = 1113
        elseif _s == 1113 then
            _U.u_D151()
            _s = 770
        else
            _s = nil
        end
    end
    if G then return table.unpack(G) end
end

function _F.fn_4()
    local B1, C, C1, G, G1, I1, J, K, O1, S, T, T1, Y1, _
    C = _G[_U.fn47(_U.fn36(8514))]
    G = C
    if not (C) then
        G = not _U.u_D131[_U.fn47(_U.fn36(8299))]
    end
    if G then
        return
    else
        J = _U.u_D182
        S = {J()}
        G = S[1]
        C = S[2]
        T = not C
        G = T
        if not (T) then
            K = not _U.u_D188
            T = K
            _ = J
            if not (K) then
                T = not _U.u_D188[_U.fn47(_U.fn36(8760))]
            end
            G = T
        end
        if G then
            return
        else
            G = M.workspace
            T = G[_U.fn47(_U.fn36(8767))]
            if not T then
                return
            else
                G = M.Vector3
                _ = G[_U.fn47(_U.fn36(8803))]
                G = _U.fn47
                K = T[G(_U.fn36(8787))]
                J = _U.u_U1
                G = "IsKeyDown"
                G = J[G]
                G = G(J,Enum[_U.fn47(_U.fn36(8690))][_U.fn47(_U.fn36(8692))])
                if G then
                    G = K[_U.fn47(_U.fn36(8344))]
                    J = _+G
                    _ = J
                end
                G = _U.u_U1
                if G:IsKeyDown(Enum[_U.fn47(_U.fn36(8690))][_U.fn47(_U.fn36(8736))]) then
                    G = _-K[_U.fn47(_U.fn36(8344))]
                    _ = G
                end
                if _U.u_U1:IsKeyDown(Enum[_U.fn47(_U.fn36(8690))][_U.fn47(_U.fn36(8831))]) then
                    _ = (_-K[_U.fn47(_U.fn36(8355))])
                end
                if _U.u_U1:IsKeyDown(Enum[_U.fn47(_U.fn36(8690))][_U.fn47(_U.fn36(8497))]) then
                    _ = (_+K[_U.fn47(_U.fn36(8355))])
                end
                if _U.u_U1:IsKeyDown(Enum[_U.fn47(_U.fn36(8690))][_U.fn47(_U.fn36(8658))]) then
                    _ = (_+Vector3[_U.fn47(_U.fn36(8332))])
                end
                if _U.u_U1:IsKeyDown(Enum[_U.fn47(_U.fn36(8690))][_U.fn47(_U.fn36(8830))]) then
                    _ = (_-Vector3[_U.fn47(_U.fn36(8332))])
                end
                B1 = _U.u_D188
                O1 = _U.fn47(_U.fn36(8232))
                C1 = J
                Y1 = J
                T1 = _[_U.fn47(_U.fn36(8495))]>0
                I1 = T1
                if T1 then
                    I1 = (_[_U.fn47(_U.fn36(8724))]*_U.u_D131[_U.fn47(_U.fn36(8466))])
                end
                G1 = I1
                if not (I1) then
                    G1 = Vector3[_U.fn47(_U.fn36(8803))]
                end
                B1[O1] = G1
                O1 = _U.fn47(_U.fn36(8787))
                return
            end
        end
    end
end

function _F.fn_163()
    local B1, C, G, H1, J, J1, K, M1, R1, S, T, _
    local _s = 1790
    while _s do
        if _s == 1790 then
            C = _G[_U.fn47(_U.fn36(8514))]
            G = C
            if C then _s = 775 else _s = 135 end
        elseif _s == 775 then
            if G then _s = 807 else _s = 792 end
        elseif _s == 135 then
            G = not _U.u_D131[_U.fn47(_U.fn36(8837))]
            _s = 775
        elseif _s == 807 then
            G = {}
            _s = nil
        elseif _s == 792 then
            C = _U.fn70C
            G = C
            if C then _s = 1512 else _s = 741 end
        elseif _s == 1512 then
            S = J
            T = _U.fn70C[_U.fn47(_U.fn36(8645))]
            C = T
            if T then _s = 1165 else _s = 1730 end
        elseif _s == 741 then
            C = G
            G = C
            if C then _s = 2001 else _s = 1438 end
        elseif _s == 1165 then
            C = _U.u_X1:GetPlayerByUserId(_U.fn70C[_U.fn47(_U.fn36(8645))])
            _s = 1730
        elseif _s == 1730 then
            G = C
            _s = 741
        elseif _s == 2001 then
            G = C[_U.fn47(_U.fn36(8694))]
            _s = 1438
        elseif _s == 1438 then
            S = G
            G = "ipairs"
            J = M[G]
            K = _U.fn_101_C
            J1 = K.GetChildren
            K = {J(J1(K))}
            G = K[1]
            _ = K[3]
            T = K[2]
            K = G
            _s = 1128
        elseif _s == 1128 then
            _,J1 = K(T,_)
            if _ then _s = 1763 else _s = 1404 end
        elseif _s == 1763 then
            H1 = J1:IsA(_U.fn47(_U.fn36(8735)))
            R1 = H1
            if H1 then _s = 707 else _s = 1843 end
        elseif _s == 1404 then
            if S then _s = 444 else _s = 1251 end
        elseif _s == 707 then
            R1 = (J1[_U.fn47(_U.fn36(8748))]~=S)
            _s = 1843
        elseif _s == 1843 then
            if R1 then _s = 1073 else _s = 1876 end
        elseif _s == 444 then
            T = J
            R1 = {_U.fn_101_C:GetChildren()}
            J1 = {ipairs(table.unpack(R1))}
            M1 = J1[3]
            K = J1[2]
            _ = J1[1]
            _s = 875
        elseif _s == 1251 then
            G = {}
            _s = nil
        elseif _s == 1073 then
            J = J1:Destroy()
            _s = 1876
        elseif _s == 1876 then
            _s = 1128
        elseif _s == 875 then
            M1,R1 = _(K,M1)
            if M1 then _s = 1567 else _s = 1468 end
        elseif _s == 1567 then
            B1 = R1:IsA(_U.fn47(_U.fn36(8735)))
            H1 = B1
            if B1 then _s = 1145 else _s = 879 end
        elseif _s == 1468 then
            if not T then _s = 1993 else _s = 58 end
        elseif _s == 1145 then
            H1 = (R1[_U.fn47(_U.fn36(8748))]==S)
            _s = 879
        elseif _s == 879 then
            if H1 then _s = 1442 else _s = 295 end
        elseif _s == 1993 then
            K = Instance[_U.fn47(_U.fn36(8599))](_U.fn47(_U.fn36(8735)))
            M1 = _U.fn47(_U.fn36(8748))
            K[M1] = S
            M1 = _U.fn47(_U.fn36(8449))
            K[M1] = Color3[_U.fn47(_U.fn36(8416))](255,80,80)
            M1 = _U.fn47(_U.fn36(8456))
            K[M1] = Color3[_U.fn47(_U.fn36(8416))](255,200,200)
            M1 = _U.fn47(_U.fn36(8763))
            K[M1] = 0.6
            M1 = _U.fn47(_U.fn36(8342))
            K[M1] = Enum[_U.fn47(_U.fn36(8347))][_U.fn47(_U.fn36(8270))]
            M1 = _U.fn47(_U.fn36(8760))
            K[M1] = _U.fn_101_C
            _s = 58
        elseif _s == 58 then
            _s = 1251
        elseif _s == 1442 then
            T = true
            _s = 1468
        elseif _s == 295 then
            _s = 875
        else
            _s = nil
        end
    end
    if G then return table.unpack(G) end
end

function _F.serverHop_2()
    local B1, C, G, G1, H1, J, J1, K, M1, R1, T, _
    local _s = 1560
    while _s do
        if _s == 1560 then
            G = "pcall"
            J = M[G]
            T = {J(function()
                local G, J1, K
                K = _U.fn47(_U.fn36(8461))
                J1 = tostring(game[_U.fn47(_U.fn36(8865))])
                _U.fn47(_U.fn36(8274))
                return _U.u_V1:JSONDecode(game:HttpGet((K.._)))
            end)}
            G = T[1]
            C = T[2]
            T = not G
            G = T
            if T then _s = 991 else _s = 1643 end
        elseif _s == 991 then
            if G then _s = 110 else _s = 1588 end
        elseif _s == 1643 then
            _ = J
            K = type(C)~=_U.fn47(_U.fn36(8585))
            T = K
            if K then _s = 443 else _s = 1272 end
        elseif _s == 110 then
            G = {}
            _s = nil
        elseif _s == 1588 then
            G = "ipairs"
            J1 = _U.fn47(_U.fn36(8518))
            M1 = {M[G](C[J1])}
            T = M1[2]
            G = M1[1]
            K = G
            _ = M1[3]
            _s = 989
        elseif _s == 443 then
            G = T
            _s = 991
        elseif _s == 1272 then
            T = (type(C[_U.fn47(_U.fn36(8518))])~=_U.fn47(_U.fn36(8585)))
            _s = 443
        elseif _s == 989 then
            _,J1 = K(T,_)
            if _ then _s = 559 else _s = 868 end
        elseif _s == 559 then
            J = A()
            I[J] = J1
            J1 = J
            H1 = I[J1][_U.fn47(_U.fn36(8616))]
            R1 = H1
            if H1 then _s = 1247 else _s = 1209 end
        elseif _s == 868 then
            G = {}
            _s = nil
        elseif _s == 1247 then
            B1 = J
            G1 = I[J1][_U.fn47(_U.fn36(8636))]<I[J1][_U.fn47(_U.fn36(8459))]
            H1 = G1
            if G1 then _s = 870 else _s = 1624 end
        elseif _s == 1209 then
            if R1 then _s = 1509 else _s = 974 end
        elseif _s == 870 then
            H1 = (I[J1][_U.fn47(_U.fn36(8616))]~=game[_U.fn47(_U.fn36(8864))])
            _s = 1624
        elseif _s == 1624 then
            R1 = H1
            _s = 1209
        elseif _s == 1509 then
            G = {}
            pcall(function()
                local G, J
                J = _U.u_Z1
                G = "TeleportToPlaceInstance"
                G = J[G]
                G = G(J,game[_U.fn47(_U.fn36(8865))],_U.fn_24_J1[_U.fn47(_U.fn36(8616))],_U.u_D14)
            end)
            _s = nil
        elseif _s == 974 then
            J1 = N(J1)
            _s = 989
        else
            _s = nil
        end
    end
    if G then return table.unpack(G) end
end

function _F.serverHop_3()
    local B1, C, G, G1, H1, J, J1, K, M1, O1, R1, T, Y1, _
    G = "pcall"
    J = M[G]
    T = {J(function()
        local G, J1, K
        K = _U.fn47(_U.fn36(8461))
        J1 = tostring(game[_U.fn47(_U.fn36(8865))])
        _U.fn47(_U.fn36(8274))
        return _U.u_V1:JSONDecode(game:HttpGet((K.._)))
    end)}
    G = T[1]
    C = T[2]
    T = not G
    G = T
    if not (T) then
        _ = J
        K = type(C)~=_U.fn47(_U.fn36(8585))
        T = K
        if not (K) then
            T = (type(C[_U.fn47(_U.fn36(8518))])~=_U.fn47(_U.fn36(8585)))
        end
        J = _
        G = T
    end
    if G then
        return
    else
        G = math[_U.fn47(_U.fn36(8613))]
        T = A()
        I[T] = J
        _ = G
        G = "ipairs"
        J = M[G]
        H1 = _U.fn47(_U.fn36(8518))
        R1 = {J(C[H1])}
        K = R1[2]
        M1 = R1[3]
        G = R1[1]
        J1 = G
        while true do
            M1,H1 = J1(K,M1)
            if not (M1) then break end
            G1 = H1[_U.fn47(_U.fn36(8616))]
            B1 = G1
            if G1 then
                O1 = J
                Y1 = H1[_U.fn47(_U.fn36(8636))]<H1[_U.fn47(_U.fn36(8459))]
                G1 = Y1
                if Y1 then
                    G1 = (H1[_U.fn47(_U.fn36(8616))]~=game[_U.fn47(_U.fn36(8864))])
                end
                B1 = G1
                J = O1
            end
            if B1 then
                J = H1[_U.fn47(_U.fn36(8636))]<_
                if J then
                    J = H1
                    B1 = H1[_U.fn47(_U.fn36(8636))]
                    I[T] = J
                    _ = B1
                end
            end
        end
        if I[T] then
            pcall(function()
                local G, J
                J = _U.u_Z1
                G = "TeleportToPlaceInstance"
                G = J[G]
                G = G(J,game[_U.fn47(_U.fn36(8865))],_U.fn_159_T[_U.fn47(_U.fn36(8616))],_U.u_D14)
            end)
        end
        return
    end
end

function _F.fn_167()
    local G
    G = _U.u_D194(false)
end

function _F.fn_45()
    local D1 = {}
    local B1, C, C1, G, G1, H1, I1, J, J1, K, L1, M1, N1, O1, P1, Q1, R1, S, S1, T, T1, U1, V1, W1, X1, Y1, Z1, _, _1
    G = M.game
    C = G:GetService("Players")
    G = "LocalPlayer"
    J = C[G]
    C = J
    S = typeof(C)~="Instance"
    G = S
    if not (S) then
        G = (C.ClassName~="Player")
    end
    if G then
        return J
    else
        S = type(C.UserId)~="number"
        G = S
        if not (S) then
            G = (C.UserId<=0)
        end
        if G then
            return J
        else
            S = type(C.AccountAge)~="number"
            G = S
            if not (S) then
                G = (C.AccountAge<0)
            end
            if G then
                return J
            else
                G = "MembershipType"
                S = C[G]
                G = M.typeof
                T = G(S)
                G = "EnumItem"
                J = T~=G
                if J then
                    return J
                else
                    G = S.EnumType
                    J = G~=Enum.MembershipType
                    if J then
                        return J
                    else
                        G = M.type
                        T = G(S.Value)
                        G = "number"
                        J = T~=G
                        if J then
                            return J
                        else
                            T = S.Value<0
                            G = T
                            if not (T) then
                                G = (S.Value>4)
                            end
                            if G then
                                return J
                            else
                                T = type(S.Name)~="string"
                                G = T
                                if not (T) then
                                    G = (#S.Name<1)
                                end
                                if G then
                                    return J
                                else
                                    T = S==Enum.MembershipType.None
                                    G = T
                                    if not (T) then
                                        G = (S==Enum.MembershipType.Premium)
                                    end
                                    J = not G
                                    if J then
                                        return J
                                    else
                                        _ = S.Value~=0
                                        G = _
                                        if _ then
                                            G = (S.Value~=4)
                                        end
                                        if G then
                                            return J
                                        else
                                            _ = S.Name~="None"
                                            G = _
                                            if _ then
                                                G = (S.Name~="Premium")
                                            end
                                            if G then
                                                return J
                                            else
                                                G = "game"
                                                J = M[G]
                                                G = "GetService"
                                                G = J[G]
                                                G = G(J,"LocalizationService")
                                                _ = G
                                                G = M.typeof
                                                K = G(_)
                                                G = "Instance"
                                                J = K~=G
                                                if J then
                                                    return J
                                                else
                                                    K = type(_.RobloxLocaleId)~="string"
                                                    G = K
                                                    if not (K) then
                                                        G = (#_.RobloxLocaleId<2)
                                                    end
                                                    if G then
                                                        return J
                                                    else
                                                        K = type(_.SystemLocaleId)~="string"
                                                        G = K
                                                        if not (K) then
                                                            G = (#_.SystemLocaleId<2)
                                                        end
                                                        if G then
                                                            return J
                                                        else
                                                            G = "game"
                                                            J = M[G]
                                                            G = "GetService"
                                                            G = J[G]
                                                            G = G(J,"MarketplaceService")
                                                            K = G
                                                            G = M.typeof
                                                            M1 = G(K)
                                                            G = "Instance"
                                                            J = M1~=G
                                                            if J then
                                                                return J
                                                            else
                                                                G = M.typeof
                                                                M1 = G(K.PromptPurchaseFinished)
                                                                G = "RBXScriptSignal"
                                                                J = M1~=G
                                                                if J then
                                                                    return J
                                                                else
                                                                    G = M.typeof
                                                                    M1 = G(K.PromptProductPurchaseFinished)
                                                                    G = "RBXScriptSignal"
                                                                    J = M1~=G
                                                                    if J then
                                                                        return J
                                                                    else
                                                                        G = "game"
                                                                        J = M[G]
                                                                        G = "GetService"
                                                                        G = J[G]
                                                                        G = G(J,"TextService")
                                                                        M1 = G
                                                                        G = M.typeof
                                                                        J1 = G(M1)
                                                                        G = "Instance"
                                                                        J = J1~=G
                                                                        if J then
                                                                            return J
                                                                        else
                                                                            G = M.Vector2
                                                                            G = G.new(10000,10000)
                                                                            J1 = G
                                                                            G = "W"
                                                                            J = M1:GetTextSize(G,12,Enum.Font.Legacy,J1)
                                                                            G = "WWWWWWWW"
                                                                            R1 = J
                                                                            H1 = M1:GetTextSize(G,12,Enum.Font.Legacy,J1)
                                                                            G = "WWWWWWWW"
                                                                            J = M1:GetTextSize(G,48,Enum.Font.Legacy,J1)
                                                                            B1 = J
                                                                            G1 = typeof(R1)~="Vector2"
                                                                            G = G1
                                                                            if not (G1) then
                                                                                Y1 = typeof(H1)~="Vector2"
                                                                                O1 = J
                                                                                G1 = Y1
                                                                                if not (Y1) then
                                                                                    G1 = (typeof(B1)~="Vector2")
                                                                                end
                                                                                G = G1
                                                                                J = O1
                                                                            end
                                                                            if G then
                                                                                return J
                                                                            else
                                                                                G1 = J
                                                                                O1 = H1.X>R1.X
                                                                                G = O1
                                                                                if O1 then
                                                                                    G = (B1.X>H1.X)
                                                                                end
                                                                                J = not G
                                                                                if J then
                                                                                    return J
                                                                                else
                                                                                    G = "game"
                                                                                    J = M[G]
                                                                                    G = "GetService"
                                                                                    G = J[G]
                                                                                    G = G(J,"CollectionService")
                                                                                    G1 = G
                                                                                    G = "_ae"
                                                                                    math.random(10000,99999)
                                                                                    O1 = (G..Y1)
                                                                                    G = M.Instance
                                                                                    G = G.new("Part")
                                                                                    Y1 = G
                                                                                    G = M.workspace
                                                                                    Y1.Parent = G
                                                                                    G1:AddTag(Y1,O1)
                                                                                    J = G1:GetTagged(O1)
                                                                                    I1 = J
                                                                                    C1 = type(I1)~="table"
                                                                                    G = C1
                                                                                    if not (C1) then
                                                                                        T1 = J
                                                                                        S1 = #I1~=1
                                                                                        C1 = S1
                                                                                        if not (S1) then
                                                                                            C1 = (I1[1]~=Y1)
                                                                                        end
                                                                                        G = C1
                                                                                    end
                                                                                    if G then
                                                                                        return Y1:Destroy()
                                                                                    else
                                                                                        G = "HasTag"
                                                                                        G = G1[G]
                                                                                        G = G(G1,Y1,O1)
                                                                                        if not G then
                                                                                            return Y1:Destroy()
                                                                                        else
                                                                                            G1:RemoveTag(Y1,O1)
                                                                                            G = #G1:GetTagged(O1)
                                                                                            if G~=0 then
                                                                                                return Y1:Destroy()
                                                                                            else
                                                                                                if G1:HasTag(Y1,O1) then
                                                                                                    return Y1:Destroy()
                                                                                                else
                                                                                                    G = "workspace"
                                                                                                    C1 = M[G]
                                                                                                    T1 = typeof(C1)~="Instance"
                                                                                                    G = T1
                                                                                                    if not (T1) then
                                                                                                        G = (C1.ClassName~="Workspace")
                                                                                                    end
                                                                                                    if G then
                                                                                                        return Y1:Destroy()
                                                                                                    else
                                                                                                        T1 = type(C1.Gravity)~="number"
                                                                                                        G = T1
                                                                                                        if not (T1) then
                                                                                                            G = (C1.Gravity<=0)
                                                                                                        end
                                                                                                        if G then
                                                                                                            return Y1:Destroy()
                                                                                                        else
                                                                                                            G = "game"
                                                                                                            J = M[G]
                                                                                                            G = "GetService"
                                                                                                            G = J[G]
                                                                                                            G = G(J,"RunService")
                                                                                                            T1 = G
                                                                                                            G = M.typeof
                                                                                                            S1 = G(T1)
                                                                                                            G = "Instance"
                                                                                                            if S1~=G then
                                                                                                                return Y1:Destroy()
                                                                                                            else
                                                                                                                G = M.type
                                                                                                                S1 = G(T1.IsClient)
                                                                                                                G = "function"
                                                                                                                if S1~=G then
                                                                                                                    return Y1:Destroy()
                                                                                                                else
                                                                                                                    G = "IsClient"
                                                                                                                    G = T1[G]
                                                                                                                    G = G(T1)
                                                                                                                    if G~=true then
                                                                                                                        return Y1:Destroy()
                                                                                                                    else
                                                                                                                        G = M.Vector3
                                                                                                                        G = G.new(2,3,4)
                                                                                                                        S1 = G
                                                                                                                        G = M.Vector3
                                                                                                                        G = G.new(5,6,7)
                                                                                                                        J = S1:Cross(G)
                                                                                                                        G = M.typeof
                                                                                                                        _1 = J
                                                                                                                        N1 = G(_1)
                                                                                                                        G = "Vector3"
                                                                                                                        J = N1~=G
                                                                                                                        if J then
                                                                                                                            return Y1:Destroy()
                                                                                                                        else
                                                                                                                            N1 = _1.X~=-3
                                                                                                                            G = N1
                                                                                                                            if not (N1) then
                                                                                                                                Q1 = J
                                                                                                                                X1 = _1.Y~=6
                                                                                                                                N1 = X1
                                                                                                                                if not (X1) then
                                                                                                                                    N1 = (_1.Z~=-3)
                                                                                                                                end
                                                                                                                                G = N1
                                                                                                                            end
                                                                                                                            if G then
                                                                                                                                return Y1:Destroy()
                                                                                                                            else
                                                                                                                                G = M.CFrame
                                                                                                                                G = G.new(10,20,30)
                                                                                                                                J = G:Inverse()
                                                                                                                                G = M.typeof
                                                                                                                                Q1 = J
                                                                                                                                X1 = G(Q1)
                                                                                                                                G = "CFrame"
                                                                                                                                if X1~=G then
                                                                                                                                    return Y1:Destroy()
                                                                                                                                else
                                                                                                                                    G = math.abs
                                                                                                                                    X1 = G((Q1.Position.X+10))
                                                                                                                                    G = 0.01
                                                                                                                                    if X1>G then
                                                                                                                                        return Y1:Destroy()
                                                                                                                                    else
                                                                                                                                        G = math.abs
                                                                                                                                        X1 = G((Q1.Position.Y+20))
                                                                                                                                        G = 0.01
                                                                                                                                        if X1>G then
                                                                                                                                            return Y1:Destroy()
                                                                                                                                        else
                                                                                                                                            G = math.abs
                                                                                                                                            X1 = G((Q1.Position.Z+30))
                                                                                                                                            G = 0.01
                                                                                                                                            if X1>G then
                                                                                                                                                return Y1:Destroy()
                                                                                                                                            else
                                                                                                                                                G = M.UDim2
                                                                                                                                                G = G.new(0.5,10,0.2,20)
                                                                                                                                                X1 = G
                                                                                                                                                G = M.UDim2
                                                                                                                                                G = G.new(0.1,5,0.1,5)
                                                                                                                                                W1 = (X1+G)
                                                                                                                                                G = M.typeof
                                                                                                                                                L1 = G(W1)
                                                                                                                                                G = "UDim2"
                                                                                                                                                if L1~=G then
                                                                                                                                                    return Y1:Destroy()
                                                                                                                                                else
                                                                                                                                                    G = math.abs
                                                                                                                                                    L1 = G((W1.X.Scale-0.6))
                                                                                                                                                    G = 0.001
                                                                                                                                                    if L1>G then
                                                                                                                                                        return Y1:Destroy()
                                                                                                                                                    else
                                                                                                                                                        L1 = W1.X.Offset~=15
                                                                                                                                                        G = L1
                                                                                                                                                        if not (L1) then
                                                                                                                                                            G = (W1.Y.Offset~=25)
                                                                                                                                                        end
                                                                                                                                                        if G then
                                                                                                                                                            return Y1:Destroy()
                                                                                                                                                        else
                                                                                                                                                            G = BrickColor.new
                                                                                                                                                            Y1.BrickColor = G("Really red")
                                                                                                                                                            G = M.typeof
                                                                                                                                                            L1 = G(Y1.Color)
                                                                                                                                                            G = "Color3"
                                                                                                                                                            J = L1~=G
                                                                                                                                                            if J then
                                                                                                                                                                return Y1:Destroy()
                                                                                                                                                            else
                                                                                                                                                                L1 = Y1.Color.R<0.99
                                                                                                                                                                G = L1
                                                                                                                                                                if not (L1) then
                                                                                                                                                                    U1 = J
                                                                                                                                                                    P1 = Y1.Color.G>0.01
                                                                                                                                                                    L1 = P1
                                                                                                                                                                    if not (P1) then
                                                                                                                                                                        L1 = (Y1.Color.B>0.01)
                                                                                                                                                                    end
                                                                                                                                                                    G = L1
                                                                                                                                                                end
                                                                                                                                                                if G then
                                                                                                                                                                    return Y1:Destroy()
                                                                                                                                                                else
                                                                                                                                                                    G = Vector3.new
                                                                                                                                                                    Y1.Size = G(4,4,4)
                                                                                                                                                                    G = Y1.Size.X
                                                                                                                                                                    if G~=4 then
                                                                                                                                                                        return Y1:Destroy()
                                                                                                                                                                    else
                                                                                                                                                                        G = "IsDescendantOf"
                                                                                                                                                                        G = Y1[G]
                                                                                                                                                                        G = G(Y1,C1)
                                                                                                                                                                        if not G then
                                                                                                                                                                            return Y1:Destroy()
                                                                                                                                                                        else
                                                                                                                                                                            Y1:Destroy()
                                                                                                                                                                            G = Y1.Parent
                                                                                                                                                                            J = G~=nil
                                                                                                                                                                            if J then
                                                                                                                                                                                return J
                                                                                                                                                                            else
                                                                                                                                                                                G = M.typeof
                                                                                                                                                                                L1 = G(Instance.new("BindableEvent").Event)
                                                                                                                                                                                G = "RBXScriptSignal"
                                                                                                                                                                                J = L1~=G
                                                                                                                                                                                if J then
                                                                                                                                                                                    return J
                                                                                                                                                                                else
                                                                                                                                                                                    G = "game"
                                                                                                                                                                                    J = M[G]
                                                                                                                                                                                    G = "GetService"
                                                                                                                                                                                    G = J[G]
                                                                                                                                                                                    G = G(J,"UserInputService")
                                                                                                                                                                                    L1 = G
                                                                                                                                                                                    G = M.typeof
                                                                                                                                                                                    U1 = G(L1:GetMouseLocation())
                                                                                                                                                                                    G = "Vector2"
                                                                                                                                                                                    J = U1~=G
                                                                                                                                                                                    if J then
                                                                                                                                                                                        return J
                                                                                                                                                                                    else
                                                                                                                                                                                        G = M.typeof
                                                                                                                                                                                        U1 = G(L1:GetPlatform())
                                                                                                                                                                                        G = "EnumItem"
                                                                                                                                                                                        J = U1~=G
                                                                                                                                                                                        if J then
                                                                                                                                                                                            return J
                                                                                                                                                                                        else
                                                                                                                                                                                            G = L1:GetPlatform().Name
                                                                                                                                                                                            J = G==""
                                                                                                                                                                                            if J then
                                                                                                                                                                                                return J
                                                                                                                                                                                            else
                                                                                                                                                                                                G = M.typeof
                                                                                                                                                                                                P1 = G(C:WaitForChild("PlayerGui"))
                                                                                                                                                                                                G = "Instance"
                                                                                                                                                                                                J = P1~=G
                                                                                                                                                                                                if J then
                                                                                                                                                                                                    return J
                                                                                                                                                                                                else
                                                                                                                                                                                                    G = "game"
                                                                                                                                                                                                    J = M[G]
                                                                                                                                                                                                    G = "GetService"
                                                                                                                                                                                                    G = J[G]
                                                                                                                                                                                                    G = G(J,"SoundService")
                                                                                                                                                                                                    P1 = G
                                                                                                                                                                                                    G = "DistanceFactor"
                                                                                                                                                                                                    J = P1[G]
                                                                                                                                                                                                    G = 0
                                                                                                                                                                                                    Z1 = J
                                                                                                                                                                                                    J = Z1<=G
                                                                                                                                                                                                    if J then
                                                                                                                                                                                                        return J
                                                                                                                                                                                                    else
                                                                                                                                                                                                        G = math.pi
                                                                                                                                                                                                        V1 = (Z1*G)
                                                                                                                                                                                                        G = math.abs
                                                                                                                                                                                                        D1[1] = G(((V1/math.pi)-Z1))
                                                                                                                                                                                                        G = 1e-05
                                                                                                                                                                                                        J = D1[1]>G
                                                                                                                                                                                                        if J then
                                                                                                                                                                                                            return J
                                                                                                                                                                                                        else
                                                                                                                                                                                                            G = M.Instance
                                                                                                                                                                                                            G = G.new("Part")
                                                                                                                                                                                                            D1[1] = G
                                                                                                                                                                                                            G = Enum.Material.Glass
                                                                                                                                                                                                            D1[1].Material = G
                                                                                                                                                                                                            G = D1[1].Material
                                                                                                                                                                                                            if G~=Enum.Material.Glass then
                                                                                                                                                                                                                return D1[1]:Destroy()
                                                                                                                                                                                                            else
                                                                                                                                                                                                                G = Enum.Material.Wood
                                                                                                                                                                                                                D1[1].Material = G
                                                                                                                                                                                                                G = D1[1].Material
                                                                                                                                                                                                                if G~=Enum.Material.Wood then
                                                                                                                                                                                                                    return D1[1]:Destroy()
                                                                                                                                                                                                                else
                                                                                                                                                                                                                    D1[1]:Destroy()
                                                                                                                                                                                                                    G = M.Instance
                                                                                                                                                                                                                    G = G.new("Frame")
                                                                                                                                                                                                                    D1[2] = G
                                                                                                                                                                                                                    G = UDim2.new
                                                                                                                                                                                                                    D1[2].Size = (G(0.5,0,1,-50))
                                                                                                                                                                                                                    D1[3] = D1[2].Size.X.Scale~=0.5
                                                                                                                                                                                                                    G = D1[3]
                                                                                                                                                                                                                    if not (D1[3]) then
                                                                                                                                                                                                                        G = (D1[2].Size.Y.Offset~=-50)
                                                                                                                                                                                                                    end
                                                                                                                                                                                                                    if G then
                                                                                                                                                                                                                        return D1[2]:Destroy()
                                                                                                                                                                                                                    else
                                                                                                                                                                                                                        D1[2]:Destroy()
                                                                                                                                                                                                                        G = M.Instance
                                                                                                                                                                                                                        G = G.new("Part")
                                                                                                                                                                                                                        D1[3] = G
                                                                                                                                                                                                                        G = Color3.fromHex
                                                                                                                                                                                                                        D1[3].Color = G("#FF00FF")
                                                                                                                                                                                                                        D1[4] = D1[3].Color.R<0.99
                                                                                                                                                                                                                        G = D1[4]
                                                                                                                                                                                                                        if not (D1[4]) then
                                                                                                                                                                                                                            G = (D1[3].Color.B<0.99)
                                                                                                                                                                                                                        end
                                                                                                                                                                                                                        if G then
                                                                                                                                                                                                                            return D1[3]:Destroy()
                                                                                                                                                                                                                        else
                                                                                                                                                                                                                            D1[3]:Destroy()
                                                                                                                                                                                                                            G = M.task
                                                                                                                                                                                                                            J = G.wait
                                                                                                                                                                                                                            G = J(0.1)
                                                                                                                                                                                                                            D1[4] = G
                                                                                                                                                                                                                            D1[5] = typeof(D1[4])~="number"
                                                                                                                                                                                                                            G = D1[5]
                                                                                                                                                                                                                            if not (D1[5]) then
                                                                                                                                                                                                                                D1[6] = J
                                                                                                                                                                                                                                D1[7] = D1[4]<=0
                                                                                                                                                                                                                                D1[5] = D1[7]
                                                                                                                                                                                                                                if not (D1[7]) then
                                                                                                                                                                                                                                    D1[5] = (D1[4]>1)
                                                                                                                                                                                                                                end
                                                                                                                                                                                                                                G = D1[5]
                                                                                                                                                                                                                                J = D1[6]
                                                                                                                                                                                                                            end
                                                                                                                                                                                                                            if G then
                                                                                                                                                                                                                                return J
                                                                                                                                                                                                                            else
                                                                                                                                                                                                                                G = "GetMouse"
                                                                                                                                                                                                                                G = C[G]
                                                                                                                                                                                                                                G = G(C)
                                                                                                                                                                                                                                J = G==nil
                                                                                                                                                                                                                                if J then
                                                                                                                                                                                                                                    return J
                                                                                                                                                                                                                                else
                                                                                                                                                                                                                                    G = M.workspace
                                                                                                                                                                                                                                    J = G.CurrentCamera
                                                                                                                                                                                                                                    D1[5] = J
                                                                                                                                                                                                                                    D1[6] = not D1[5]
                                                                                                                                                                                                                                    G = D1[6]
                                                                                                                                                                                                                                    if not (D1[6]) then
                                                                                                                                                                                                                                        G = (D1[5].FieldOfView<=0)
                                                                                                                                                                                                                                    end
                                                                                                                                                                                                                                    if G then
                                                                                                                                                                                                                                        return J
                                                                                                                                                                                                                                    else
                                                                                                                                                                                                                                        G = M.workspace
                                                                                                                                                                                                                                        G = G.Terrain.WaterColor
                                                                                                                                                                                                                                        J = G==Color3.new(0,0,0)
                                                                                                                                                                                                                                        if J then
                                                                                                                                                                                                                                            return J
                                                                                                                                                                                                                                        else
                                                                                                                                                                                                                                            G = "Character"
                                                                                                                                                                                                                                            D1[7] = C[G]
                                                                                                                                                                                                                                            G = D1[7]
                                                                                                                                                                                                                                            if D1[7] then
                                                                                                                                                                                                                                                G = D1[7]:FindFirstChild("Humanoid")
                                                                                                                                                                                                                                            end
                                                                                                                                                                                                                                            if G then
                                                                                                                                                                                                                                                G = "Humanoid"
                                                                                                                                                                                                                                                J = D1[7]:FindFirstChild(G)
                                                                                                                                                                                                                                                D1[8] = J
                                                                                                                                                                                                                                                D1[9] = D1[8].Health<0
                                                                                                                                                                                                                                                G = D1[9]
                                                                                                                                                                                                                                                if not (D1[9]) then
                                                                                                                                                                                                                                                    G = (D1[8].MaxHealth<=0)
                                                                                                                                                                                                                                                end
                                                                                                                                                                                                                                                if G then
                                                                                                                                                                                                                                                    return J
                                                                                                                                                                                                                                                else
                                                                                                                                                                                                                                                    G = "game"
                                                                                                                                                                                                                                                    J = M[G]
                                                                                                                                                                                                                                                    G = "GetService"
                                                                                                                                                                                                                                                    G = J[G]
                                                                                                                                                                                                                                                    G = G(J,"GuiService")
                                                                                                                                                                                                                                                    D1[8] = G
                                                                                                                                                                                                                                                    G = M.type
                                                                                                                                                                                                                                                    D1[9] = G(D1[8].IsTenFootInterface)
                                                                                                                                                                                                                                                    G = "function"
                                                                                                                                                                                                                                                    J = D1[9]~=G
                                                                                                                                                                                                                                                    if J then
                                                                                                                                                                                                                                                        return J
                                                                                                                                                                                                                                                    else
                                                                                                                                                                                                                                                        G = "game"
                                                                                                                                                                                                                                                        J = M[G]
                                                                                                                                                                                                                                                        G = "GetService"
                                                                                                                                                                                                                                                        G = J[G]
                                                                                                                                                                                                                                                        G = G(J,"StarterGui")
                                                                                                                                                                                                                                                        D1[9] = G
                                                                                                                                                                                                                                                        G = M.type
                                                                                                                                                                                                                                                        D1[10] = G(D1[9].GetCoreGuiEnabled)
                                                                                                                                                                                                                                                        G = "function"
                                                                                                                                                                                                                                                        J = D1[10]~=G
                                                                                                                                                                                                                                                        if J then
                                                                                                                                                                                                                                                            return J
                                                                                                                                                                                                                                                        else
                                                                                                                                                                                                                                                            G = Enum.CoreGuiType.All
                                                                                                                                                                                                                                                            D1[10] = D1[9]:GetCoreGuiEnabled(G)
                                                                                                                                                                                                                                                            G = M.typeof
                                                                                                                                                                                                                                                            D1[11] = G(D1[10])
                                                                                                                                                                                                                                                            G = "boolean"
                                                                                                                                                                                                                                                            J = D1[11]~=G
                                                                                                                                                                                                                                                            if J then
                                                                                                                                                                                                                                                                return J
                                                                                                                                                                                                                                                            else
                                                                                                                                                                                                                                                                G = "game"
                                                                                                                                                                                                                                                                J = M[G]
                                                                                                                                                                                                                                                                G = "GetService"
                                                                                                                                                                                                                                                                G = J[G]
                                                                                                                                                                                                                                                                G = G(J,"TeleportService")
                                                                                                                                                                                                                                                                D1[11] = G
                                                                                                                                                                                                                                                                G = M.type
                                                                                                                                                                                                                                                                D1[12] = G(D1[11].GetArrivingTeleportGui)
                                                                                                                                                                                                                                                                G = "function"
                                                                                                                                                                                                                                                                J = D1[12]~=G
                                                                                                                                                                                                                                                                if J then
                                                                                                                                                                                                                                                                    return J
                                                                                                                                                                                                                                                                else
                                                                                                                                                                                                                                                                    G = M.Instance
                                                                                                                                                                                                                                                                    G = G.new("Folder")
                                                                                                                                                                                                                                                                    D1[12] = G
                                                                                                                                                                                                                                                                    math.random(1000,9999)
                                                                                                                                                                                                                                                                    G = "_f"..D1[15]
                                                                                                                                                                                                                                                                    D1[12].Name = G
                                                                                                                                                                                                                                                                    G = M.Instance
                                                                                                                                                                                                                                                                    G = G.new("Part")
                                                                                                                                                                                                                                                                    D1[13] = G
                                                                                                                                                                                                                                                                    G = "p1"
                                                                                                                                                                                                                                                                    D1[13].Name = G
                                                                                                                                                                                                                                                                    G = true
                                                                                                                                                                                                                                                                    D1[13].Anchored = G
                                                                                                                                                                                                                                                                    G = D1[12]
                                                                                                                                                                                                                                                                    D1[13].Parent = G
                                                                                                                                                                                                                                                                    G = M.Instance
                                                                                                                                                                                                                                                                    G = G.new("Part")
                                                                                                                                                                                                                                                                    D1[14] = G
                                                                                                                                                                                                                                                                    G = "p2"
                                                                                                                                                                                                                                                                    D1[14].Name = G
                                                                                                                                                                                                                                                                    G = true
                                                                                                                                                                                                                                                                    D1[14].Anchored = G
                                                                                                                                                                                                                                                                    G = D1[12]
                                                                                                                                                                                                                                                                    D1[14].Parent = G
                                                                                                                                                                                                                                                                    D1[15] = D1[12]:GetDescendants()
                                                                                                                                                                                                                                                                    D1[16] = typeof(D1[15])~="table"
                                                                                                                                                                                                                                                                    G = D1[16]
                                                                                                                                                                                                                                                                    if not (D1[16]) then
                                                                                                                                                                                                                                                                        G = (#D1[15]~=2)
                                                                                                                                                                                                                                                                    end
                                                                                                                                                                                                                                                                    if G then
                                                                                                                                                                                                                                                                        return D1[12]:Destroy()
                                                                                                                                                                                                                                                                    else
                                                                                                                                                                                                                                                                        D1[16] = D1[12]:Clone()
                                                                                                                                                                                                                                                                        D1[17] = D1[16].Parent~=nil
                                                                                                                                                                                                                                                                        G = D1[17]
                                                                                                                                                                                                                                                                        if not (D1[17]) then
                                                                                                                                                                                                                                                                            G = (#D1[16]:GetChildren()~=2)
                                                                                                                                                                                                                                                                        end
                                                                                                                                                                                                                                                                        if G then
                                                                                                                                                                                                                                                                            D1[12]:Destroy()
                                                                                                                                                                                                                                                                            return D1[16]:Destroy()
                                                                                                                                                                                                                                                                        else
                                                                                                                                                                                                                                                                            D1[12]:ClearAllChildren()
                                                                                                                                                                                                                                                                            G = #D1[12]:GetChildren()
                                                                                                                                                                                                                                                                            if G~=0 then
                                                                                                                                                                                                                                                                                D1[12]:Destroy()
                                                                                                                                                                                                                                                                                return D1[16]:Destroy()
                                                                                                                                                                                                                                                                            else
                                                                                                                                                                                                                                                                                G = "game"
                                                                                                                                                                                                                                                                                D1[12]:Destroy()
                                                                                                                                                                                                                                                                                D1[16]:Destroy()
                                                                                                                                                                                                                                                                                J = M[G]
                                                                                                                                                                                                                                                                                G = "GetService"
                                                                                                                                                                                                                                                                                G = J[G]
                                                                                                                                                                                                                                                                                G = G(J,"RunService")
                                                                                                                                                                                                                                                                                D1[17] = G
                                                                                                                                                                                                                                                                                G = "game"
                                                                                                                                                                                                                                                                                J = M[G]
                                                                                                                                                                                                                                                                                G = "GetService"
                                                                                                                                                                                                                                                                                G = J[G]
                                                                                                                                                                                                                                                                                G = G(J,"RunService")
                                                                                                                                                                                                                                                                                J = D1[17]~=G
                                                                                                                                                                                                                                                                                if J then
                                                                                                                                                                                                                                                                                    return J
                                                                                                                                                                                                                                                                                else
                                                                                                                                                                                                                                                                                    return true
                                                                                                                                                                                                                                                                                end
                                                                                                                                                                                                                                                                            end
                                                                                                                                                                                                                                                                        end
                                                                                                                                                                                                                                                                    end
                                                                                                                                                                                                                                                                end
                                                                                                                                                                                                                                                            end
                                                                                                                                                                                                                                                        end
                                                                                                                                                                                                                                                    end
                                                                                                                                                                                                                                                end
                                                                                                                                                                                                                                            else
                                                                                                                                                                                                                                                G = "game"
                                                                                                                                                                                                                                                J = M[G]
                                                                                                                                                                                                                                                G = "GetService"
                                                                                                                                                                                                                                                G = J[G]
                                                                                                                                                                                                                                                G = G(J,"GuiService")
                                                                                                                                                                                                                                                D1[8] = G
                                                                                                                                                                                                                                                G = M.type
                                                                                                                                                                                                                                                D1[9] = G(D1[8].IsTenFootInterface)
                                                                                                                                                                                                                                                G = "function"
                                                                                                                                                                                                                                                J = D1[9]~=G
                                                                                                                                                                                                                                                if J then
                                                                                                                                                                                                                                                    return J
                                                                                                                                                                                                                                                else
                                                                                                                                                                                                                                                    G = "game"
                                                                                                                                                                                                                                                    J = M[G]
                                                                                                                                                                                                                                                    G = "GetService"
                                                                                                                                                                                                                                                    G = J[G]
                                                                                                                                                                                                                                                    G = G(J,"StarterGui")
                                                                                                                                                                                                                                                    D1[9] = G
                                                                                                                                                                                                                                                    G = M.type
                                                                                                                                                                                                                                                    D1[10] = G(D1[9].GetCoreGuiEnabled)
                                                                                                                                                                                                                                                    G = "function"
                                                                                                                                                                                                                                                    J = D1[10]~=G
                                                                                                                                                                                                                                                    if J then
                                                                                                                                                                                                                                                        return J
                                                                                                                                                                                                                                                    else
                                                                                                                                                                                                                                                        G = Enum.CoreGuiType.All
                                                                                                                                                                                                                                                        D1[10] = D1[9]:GetCoreGuiEnabled(G)
                                                                                                                                                                                                                                                        G = M.typeof
                                                                                                                                                                                                                                                        D1[11] = G(D1[10])
                                                                                                                                                                                                                                                        G = "boolean"
                                                                                                                                                                                                                                                        J = D1[11]~=G
                                                                                                                                                                                                                                                        if J then
                                                                                                                                                                                                                                                            return J
                                                                                                                                                                                                                                                        else
                                                                                                                                                                                                                                                            G = "game"
                                                                                                                                                                                                                                                            J = M[G]
                                                                                                                                                                                                                                                            G = "GetService"
                                                                                                                                                                                                                                                            G = J[G]
                                                                                                                                                                                                                                                            G = G(J,"TeleportService")
                                                                                                                                                                                                                                                            D1[11] = G
                                                                                                                                                                                                                                                            G = M.type
                                                                                                                                                                                                                                                            D1[12] = G(D1[11].GetArrivingTeleportGui)
                                                                                                                                                                                                                                                            G = "function"
                                                                                                                                                                                                                                                            J = D1[12]~=G
                                                                                                                                                                                                                                                            if J then
                                                                                                                                                                                                                                                                return J
                                                                                                                                                                                                                                                            else
                                                                                                                                                                                                                                                                G = M.Instance
                                                                                                                                                                                                                                                                G = G.new("Folder")
                                                                                                                                                                                                                                                                D1[12] = G
                                                                                                                                                                                                                                                                math.random(1000,9999)
                                                                                                                                                                                                                                                                G = "_f"..D1[15]
                                                                                                                                                                                                                                                                D1[12].Name = G
                                                                                                                                                                                                                                                                G = M.Instance
                                                                                                                                                                                                                                                                G = G.new("Part")
                                                                                                                                                                                                                                                                D1[13] = G
                                                                                                                                                                                                                                                                G = "p1"
                                                                                                                                                                                                                                                                D1[13].Name = G
                                                                                                                                                                                                                                                                G = true
                                                                                                                                                                                                                                                                D1[13].Anchored = G
                                                                                                                                                                                                                                                                G = D1[12]
                                                                                                                                                                                                                                                                D1[13].Parent = G
                                                                                                                                                                                                                                                                G = M.Instance
                                                                                                                                                                                                                                                                G = G.new("Part")
                                                                                                                                                                                                                                                                D1[14] = G
                                                                                                                                                                                                                                                                G = "p2"
                                                                                                                                                                                                                                                                D1[14].Name = G
                                                                                                                                                                                                                                                                G = true
                                                                                                                                                                                                                                                                D1[14].Anchored = G
                                                                                                                                                                                                                                                                G = D1[12]
                                                                                                                                                                                                                                                                D1[14].Parent = G
                                                                                                                                                                                                                                                                D1[15] = D1[12]:GetDescendants()
                                                                                                                                                                                                                                                                D1[16] = typeof(D1[15])~="table"
                                                                                                                                                                                                                                                                G = D1[16]
                                                                                                                                                                                                                                                                if not (D1[16]) then
                                                                                                                                                                                                                                                                    G = (#D1[15]~=2)
                                                                                                                                                                                                                                                                end
                                                                                                                                                                                                                                                                if G then
                                                                                                                                                                                                                                                                    return D1[12]:Destroy()
                                                                                                                                                                                                                                                                else
                                                                                                                                                                                                                                                                    D1[16] = D1[12]:Clone()
                                                                                                                                                                                                                                                                    D1[17] = D1[16].Parent~=nil
                                                                                                                                                                                                                                                                    G = D1[17]
                                                                                                                                                                                                                                                                    if not (D1[17]) then
                                                                                                                                                                                                                                                                        G = (#D1[16]:GetChildren()~=2)
                                                                                                                                                                                                                                                                    end
                                                                                                                                                                                                                                                                    if G then
                                                                                                                                                                                                                                                                        D1[12]:Destroy()
                                                                                                                                                                                                                                                                        return D1[16]:Destroy()
                                                                                                                                                                                                                                                                    else
                                                                                                                                                                                                                                                                        D1[12]:ClearAllChildren()
                                                                                                                                                                                                                                                                        G = #D1[12]:GetChildren()
                                                                                                                                                                                                                                                                        if G~=0 then
                                                                                                                                                                                                                                                                            D1[12]:Destroy()
                                                                                                                                                                                                                                                                            return D1[16]:Destroy()
                                                                                                                                                                                                                                                                        else
                                                                                                                                                                                                                                                                            G = "game"
                                                                                                                                                                                                                                                                            D1[12]:Destroy()
                                                                                                                                                                                                                                                                            D1[16]:Destroy()
                                                                                                                                                                                                                                                                            J = M[G]
                                                                                                                                                                                                                                                                            G = "GetService"
                                                                                                                                                                                                                                                                            G = J[G]
                                                                                                                                                                                                                                                                            G = G(J,"RunService")
                                                                                                                                                                                                                                                                            D1[17] = G
                                                                                                                                                                                                                                                                            G = "game"
                                                                                                                                                                                                                                                                            J = M[G]
                                                                                                                                                                                                                                                                            G = "GetService"
                                                                                                                                                                                                                                                                            G = J[G]
                                                                                                                                                                                                                                                                            G = G(J,"RunService")
                                                                                                                                                                                                                                                                            J = D1[17]~=G
                                                                                                                                                                                                                                                                            if J then
                                                                                                                                                                                                                                                                                return J
                                                                                                                                                                                                                                                                            else
                                                                                                                                                                                                                                                                                return true
                                                                                                                                                                                                                                                                            end
                                                                                                                                                                                                                                                                        end
                                                                                                                                                                                                                                                                    end
                                                                                                                                                                                                                                                                end
                                                                                                                                                                                                                                                            end
                                                                                                                                                                                                                                                        end
                                                                                                                                                                                                                                                    end
                                                                                                                                                                                                                                                end
                                                                                                                                                                                                                                            end
                                                                                                                                                                                                                                        end
                                                                                                                                                                                                                                    end
                                                                                                                                                                                                                                end
                                                                                                                                                                                                                            end
                                                                                                                                                                                                                        end
                                                                                                                                                                                                                    end
                                                                                                                                                                                                                end
                                                                                                                                                                                                            end
                                                                                                                                                                                                        end
                                                                                                                                                                                                    end
                                                                                                                                                                                                end
                                                                                                                                                                                            end
                                                                                                                                                                                        end
                                                                                                                                                                                    end
                                                                                                                                                                                end
                                                                                                                                                                            end
                                                                                                                                                                        end
                                                                                                                                                                    end
                                                                                                                                                                end
                                                                                                                                                            end
                                                                                                                                                        end
                                                                                                                                                    end
                                                                                                                                                end
                                                                                                                                            end
                                                                                                                                        end
                                                                                                                                    end
                                                                                                                                end
                                                                                                                            end
                                                                                                                        end
                                                                                                                    end
                                                                                                                end
                                                                                                            end
                                                                                                        end
                                                                                                    end
                                                                                                end
                                                                                            end
                                                                                        end
                                                                                    end
                                                                                end
                                                                            end
                                                                        end
                                                                    end
                                                                end
                                                            end
                                                        end
                                                    end
                                                end
                                            end
                                        end
                                    end
                                end
                            end
                        end
                    end
                end
            end
        end
    end
end

-- ==================== MAIN APPLICATION ====================
do
    local D1 = {}
    local A1, B1, C1, E1, G, G1, H1, I1, J, J1, K, L1, M1, O1, P1, R1, S, S1, T, T1, U1, V1, W1, X1, Y1, Z1, _, _1
    local _s = 1986
    while _s do
        if _s == 1986 then
            G = 1
            T = 20000
            _ = 1
            K = _<0
            S = G-_
            _s = 299
        elseif _s == 299 then
            S = S+_
            G = S<=T
            G = not K and G
            G = (K and (S>=T)) or G
            if G then _s = 712 else _s = 355 end
        elseif _s == 712 then
            G = "pcall"
            G = M[G](_F.fn_29)
            _s = 299
        elseif _s == 355 then
            G = M.coroutine
            G = G.wrap(_F.fn_19)
            G()
            G = "a9380"
            if M[G] then _s = 925 else _s = 367 end
        elseif _s == 925 then
            G = "error"
            G = M[G]("uhh u got detected")
            _s = 1888
        elseif _s == 367 then
            G = v2354
            if v2354 then _s = 162 else _s = 548 end
        elseif _s == 1888 then
            if true then _s = 315 else _s = 630 end
        elseif _s == 162 then
            G = (v2354==z937597)
            _s = 548
        elseif _s == 548 then
            if G then _s = 221 else _s = 380 end
        elseif _s == 315 then
            _s = 1888
        elseif _s == 630 then
            _s = 367
        elseif _s == 221 then
            G = "error"
            G = M[G]("son u got detected ")
            _s = 1562
        elseif _s == 380 then
            G = "game"
            J = M[G]
            G = "GetService"
            G = J[G]
            G = G(J,"MemStorageService")
            S = G
            G = M.math
            G = G.log(100,10)
            T = G
            G = "FhriiXploit"
            S:SetItem(G,tostring(T))
            G = "tonumber"
            G = M[G](S:GetItem("FhriiXploit"))
            _ = G
            G = nil
            if _==G then _s = 273 else _s = 908 end
        elseif _s == 1562 then
            if true then _s = 1545 else _s = 1862 end
        elseif _s == 273 then
            G = "error"
            G = M[G]("By @FhriiXploit",0)
            _s = 908
        elseif _s == 908 then
            G = math.abs
            K = G((_-2))
            G = 1e-05
            if K>G then _s = 1230 else _s = 1018 end
        elseif _s == 1545 then
            _s = 1562
        elseif _s == 1862 then
            _s = 380
        elseif _s == 1230 then
            G = "error"
            G = M[G]("By @FhriiXploit",0)
            _s = 1018
        elseif _s == 1018 then
            G = "game"
            J = M[G]
            G = "GetService"
            G = J[G]
            G = G(J,"CollectionService")
            K = G
            G = "VH_"
            tostring(math.floor((math.log(8,2)*1000)))
            J = G..J1
            G = M.Instance
            M1 = J
            G = G.new("Part")
            J1 = G
            G = M.workspace
            J1.Parent = G
            K:AddTag(J1,M1)
            G = M.type
            R1 = K:GetTagged(M1)
            H1 = G(R1)
            G = "table"
            if H1~=G then _s = 1935 else _s = 340 end
        elseif _s == 1935 then
            G = "error"
            G = M[G]("By @FhriiXploit",0)
            _s = 340
        elseif _s == 340 then
            G = #R1
            if G~=1 then _s = 1929 else _s = 1141 end
        elseif _s == 1929 then
            G = "error"
            G = M[G]("By @FhriiXploit",0)
            _s = 1141
        elseif _s == 1141 then
            G = R1[1]
            if G~=J1 then _s = 1372 else _s = 1566 end
        elseif _s == 1372 then
            G = "error"
            G = M[G]("By @FhriiXploit",0)
            _s = 1566
        elseif _s == 1566 then
            K:RemoveTag(J1,M1)
            G = #K:GetTagged(M1)
            if G~=0 then _s = 1841 else _s = 711 end
        elseif _s == 1841 then
            G = "error"
            G = M[G]("By @FhriiXploit",0)
            _s = 711
        elseif _s == 711 then
            G = "game"
            J1:Destroy()
            J = M[G]
            G = "GetService"
            G = J[G]
            G = G(J,"SoundService")
            B1 = G
            G = "DistanceFactor"
            G1 = B1[G]
            G = 0
            if G1<=G then _s = 1293 else _s = 1 end
        elseif _s == 1293 then
            G = "error"
            G = M[G]("By @FhriiXploit",0)
            _s = 1
        elseif _s == 1 then
            G = math.pi
            O1 = (G1*G)
            G = math.pi
            Y1 = (O1/G)
            G = math.abs
            I1 = G((Y1-G1))
            G = 1e-05
            if I1>G then _s = 40 else _s = 1071 end
        elseif _s == 40 then
            G = "error"
            G = M[G]("By @FhriiXploit",0)
            _s = 1071
        elseif _s == 1071 then
            G = "FhriiXploit"
            S:SetItem(G,tostring(math.floor((O1*10000))))
            G = "tonumber"
            G = M[G](S:GetItem("FhriiXploit"))
            I1 = G
            G = nil
            if I1==G then _s = 261 else _s = 37 end
        elseif _s == 261 then
            G = "error"
            G = M[G]("By @FhriiXploit",0)
            _s = 37
        elseif _s == 37 then
            G = math.floor
            if I1~=(G((O1*10000))) then _s = 1458 else _s = 1954 end
        elseif _s == 1458 then
            G = "error"
            G = M[G]("By @FhriiXploit",0)
            _s = 1954
        elseif _s == 1954 then
            if _F.fn_184() then _s = 1555 else _s = 771 end
        elseif _s == 1555 then
            G = "print"
            G = M[G]("pass")
            _s = 814
        elseif _s == 771 then
            G = "print"
            G = M[G]("Montaser was here")
            G = {}
            _s = nil
        elseif _s == 814 then
            G = ";g<57EfQQIKlDcRKmn5dD4$."
            J = {G,";bN'lK57H*X-/`jOT";";d=HtCP@P3MZ",";biC`BTJJ",";epuGMfWWEBlj",";fQ_tK`",";b`L;MN3sE",";b21jE282XCkZ&HEf=LrE+Ng<;Mfd:Q@4*kP\\GJiOEL";";dZ/hTE";";fQF",";gN@uFg7A",";f2",";gX1/Bnc";";gj@6H[5";";fuu&Nr",";f@VHClaTjMZ";";do";";gX=7H?aROLB";";d=HcH#SQ";";gEn[H=_tJRr4:$CNT";";futpLl%+/W/5P?Mh[40DMn",";aumgDO>a(E.`sTN-TA`Gl",";eMAMH2";";ehG6DL2";";cdmpEgQ",";bMsnHtACm;jEJjI%:";";eUQ@LPl";";d+lm@sNHFNJiJ",";fQ6)Xa4]#",";f.Y:Fc_p";";c-tVQB-uMKlm",";audq";";epuULkP";";b21jE282XCkY]*M/\\rK:60a;Q$*",";b21jE282XCkY].Km70,Bn^\\DH[5",";cmaeFo";";g`_.FbYH^FbYe";";b2mbE-Y`3Q&B`gNe)1e";";ehAD",";c'$JH#C3IF,PfoO*,Df",";d+*nDMVMCSU>U'OG<",";bE0kDG5hNL3-UPBnM;CLP]nLFEr1Hg4kQINS];5MMR+8:4%_dG*Ru-NI-!",";bN3jHY]LDNJ.",";d4*YM2n!IR<)JaAS[UKMj]0C_q'j)R<1$*F_Q3(LMpFPDbbtIKt;>YAUH1bOa*./QN",";bN0hMM[FJ",";bM:UJSge",";fJ:[FJtIOP5",";b`6lFd6p!",";gF\",Eikc";";bN1-J[.mdKK)PZ";";g*K";";cdgQLl%4;";";fJ:[FL5V1;ji%";";fJ\"CF8";";bMsnHtACm0S=M*L37UPMOB-KF`**",";c'$JH#C3IF,PfoO*,DfWe=rDK8+)^F`;DQ";";f.PPFh)1$";";g`_?CB";";fR(rEJ+";";eC06DMj%*LN\\O",";c[mrKm@]k",";hB^DDZ",";a!Z4";";cmaeG.VL#E/ocoMZ",";c7b#N*:@\\Klr;q",";br-^H>oF$XGLt?O`L";";c&a7E.j3iLB",";c&a7E.j3iLH]QmFNfPXB8CSnB9mXt";";gEn[H=_tJ`4,";";bN0hMM[(D=_!,IDieaKMMQCbK`";";bN1-J[/:6H$!5l=o",";cnF0DL6u#KQW;jGl";";gNSKDg5s";";g3AEE0YM";";g3(tF/*c$Q'M",";b21jE282XCkZ&HEf=LrE+Ng<;Mfd:Q@4*k";";c7b#N6#7bGF<I";";gNA9DMVtHNH]F";";f@VHH>S=n",";eM)0Gl";";gWeJK)",";eqJ?Q&V2d<JC",";g`G'Mi!<:22fOhHB42uL6dP37>nHKW[W!k.8WTj3S=";";g5<pSU5t";";eqJ5HYW";";gX=7H?0",";eqGP",";gX=7GYFNMQ&^1",";c&m:H:*a4FGc,q";";b[",";fQ6!L5C;7L38Pp";";b;^XH@:ZeM3+(>R[%c/G;*rqP'pAgM/\\*WGA;8:Ke/+)NI*EtF4QCi";";eCl/OHjP",";cmaQFc)6-FP(bT\\uU:BGA[",";eV/.F.!";";f@VHO-#ckFL@$O",";_+&aYeWrB",";bN3tHZN#'NJ.",";g3AE[Yg3%Gl";";g3(qL]",";f.Y:;ji=",";e_PRAUB.";";d=0\\MiEgB";";eV50Gl",";cIUXOGo03DKp64Kl;fo5'r-4I\"cNmcu4GdO)T5ZH<5GiHZ#6nOctH`F8";";g<\"nEMJA<AH",";c&mAL3]pnD0gMVems?#EbR5<Ar(/CYUFQi",";b<!jLk0MuFdCmmFc6",";d+<cNg4+>L3[H2G)q<ILQq",";eV##";";gNA9DMW7MF+\\Un";";cR^fFI@)hM#",";fm>3IXA`Rc[9GNd\"dU6MMZA1H\\m,cO)Ti!E-P-AO,ZqTH>oF7Km@6uM1_Xh01BcBBOR!UQ$+g4Knt(/OG/O)HS:@mEKEtoEKHEaFf@^QA<i7ALREq";";fJ:[FJsMBFo";";d\"X;H=_tNOI#",";bN0hE0XpjH\"I";";bN3jMi!;",";c[I>FH;AA",";ga70BW_",";bE0kDG4ZC5\"^NjE5YI)Ck87!RZMr7AXS6uBnH";";gW>7Ap/!%";";gWeHBE",";c7O[Fd<";";d=?kPF7\\Z",";e)EITrS",";g3AE[Yg3%Gp9:;FGYib9o*^^N+HRD";";cIUYKkls!N/Nd^KmW",";c7b#N003G",";c-tV",";b21jE282XCkZSFLP15CFc^O2CM@M",";fIeEMi!;",";audiLB",";auglAT4\"",";f@VHO-#ckFGg",";b30pK5Z]ZYc3Y-Q$R/CHZ+k\"M.S1";";br?pNerV",";g`_.FbYHaM0\"R";";b2alP5",";eVG:H\"2#?O,s",";bE1.G*&,eDig?CB)";";biC2EKQC";";gNS@FHpobd?B=";";fQ6%CQ<4LF+\\Un",";aumpOHbf>VKJ;N";";e_50KQTn$DN0>";";_\\";";eVG:MZ",";cR^=H\"E/;H\":f,";";gF\",EfQQIKfX.(TQtm@MN)]";";d\"`aUm?=`FkW.(K6%";";aNe",";eq>7K56<_",";eD/FATgIp",";c-tVP*L-BK)",";b_sjP)kP";";fcesMi!;";";bE<rF8";";eM21H2",";gNS-FcM+";";b21jE282XCkZ&HEf=LrE+Ng<";";bNBtG):U#<0`f$O8";";f@\\:Fc`#UQ%spBA,",";c[IKDi9HqI/";";gNS/H\"hY[;icWmKE",";cmaQFc)6-FP(bT\\uLa-C6*@>U6'eSKo?";";c-t]KQVAr:iV>:O%B";";gNA9DMS",";gj@6H\"D$",";dYfMH>/*";";fJ:[FL5n4AUAN=Dif9rQuR^uR/",";d4*`Kj8bZ=-].rO8",";cJ%)I;k6iQ2";";ga7:D0gkRG\\)bQJUI",";eCE<D6d`)",";dt#oAH";";c&O%OcG]hL&",";f)";";b<!jLk0MuFd@3-CoNM:Ddd/",";gF\",E`&<dM1]j";";eqAERrW)bL2V_";";atnkDMj%*LN\\O";";d+=$Dj>8qRqZo!BnQ",";eV/-E-\\U\"KlrK_K5Z`e-B!\"gU4Qs%H]Dfr";";gj@6H\"DtSLB",";d,ESRq$P[H?_f<E/p?EFE*A%",";eD)JEKQ+";";br6pNg4R+";";d43\\G\\(s",";_,:i87na-";";biC#N00,",";c[UOKlqG";";e^K5CO,",";b21jE282XCkZYHKmIG";";gWeHBW.2NK)";";c7b#N*(\"BR</",";gWG?H2";";g3PEDMsA";";b_sjO3Vj$FcH",";c.7H";";c&O#LkU]";";b`4+BmG&DOCW9[",";eM21H>*";";eqGJDKoi5GE?rbFF-`8";";d=?kI:[MY",";_O&OEe]:,F3e6JA8mZX5BDmCHEW9\\Q&NCNK8Z[kQ'#d*4h89h";";d5&hFGPcc";";eqG6DOP^+H$\"jR";";gWe:K5HZg",";gNS-",";fQMhGl";";bM_1Ll$G!",";_+0EL<56/",";gF\",Ee=",";bN1*DKoi5GE;";";c&mACT>4e\\c",";cms^LN6r",";eV/=CPd`",";gWY1M2#e:MM6%q";";cR[WLNr";";eUH&NHT;[O8";";e^N6",";b`BoFc_p";";c%:=H\"D#;";";f@j";";ga7:GDqr2HN";";b;^XH@<5KO,AdiD/`U'G%iXsBl/,CK@Y(&K6C'lO,f]p";";biaCGl",";cIIJJr#:uH$0",";e_50KQU+2NJ.";";eD&<";";d,ESRq$P[H?`A.GEA5O";";eCEBM,eVBQ2";";bMsoKPui\"Rr=@>A9Dj6Lm<;";";d*mJE.h/-NJMblO)gYKF!tmcR`&]VDgR1rdWC;%4H5VdM#",";cmaeG.VL#L22L#L1uQ[",";f.0";";_,gsYeWrB",";gNG$H>ec",";e'``@psH",";d4NlG*R#jK)",";g<Q3Lir",";_,gI4?,I5",";_,gu[)bA>";";b<!jLk0MuFd@3-C]",";eq>7K542$OAM-WFd6fdGQ";";g<GIH#JCk",";fQ62OO0J[NKK?KM?";";egS[M0*BuL0JOqM?";";bN0fDgV";";bN0hG\\Mp";";b30pK5Z]Z";";d=?kI:[L";";b21jE282XCkZ&HEf=LrE+Ng<@ukSpD1%=VM3)_BQi",";gNS1M0*EP";";b21jE282XCkZ&HEf=LrE+k_`E-6ej",";audqe8'Z(Q'M";";b)pfH=`87G+E;bLP#";";g`E";";d+<bKnd[-M2-n1OcYn",";f.55O'RTRKlm",";eVG;E/^'5:m$lc",";_3T5BSD:[Km!";";h\\q=Bla";";d*mJE.h/-NJM`",";d+0p@s)jM<gAc$AUJ$BKS9",";g`G'MnCk",";d=?kI:[M\"ObS8";";gWM4Jr\"8`N;";";c[IMMiEd:";";d4O*KQ3&l",";f@VHDO\"^iH\"O*gEeX",";g*//";";b2amL3-:2MMV",";cdmpF+\\LUPF2",";c&NnF/Xq*H>eB";";cJ%)I;k6iQ>:SfHBjeAN0O";";cdgTF/*c$Q'M",";cIUXOGo03DKnX=IWT7#De*P";";gNS?F,uC";";b<!jLk0MuFdCmmFc=[nH%omlO+*@[1jXSONLYreObo3KP)Y(",";flGbE+O&4A7]jo@ru9m";";cn3sGbBh_F4Qo+GE7f03f8T9XDNA8Nb;cSgin'XDa98#3<",";gNA9DMVA:OFm",";gN@uFg7BV";";c-tgOCO!'G*SPNYG6,`F`@",";d*mJE.h8;RsK\")",";b21jDu";";g3(qLl%4;es;AKTOj4nDfC_tNbNHc",";d\"`aEikFRFbX[CFEVMBFT",";_,_R^-\"g)",";b_sjO3VH^Q%aJ";";cmaQFc)6-FK:+QL1uQ[";";cmaQFc)6-F8",";g3N",";f.J29oo";";gWJ+NHT2^PD`e.Fa=",";b21jE3jJ*ODL&!Fa@5FQ\"t3$BE",";fJ:aDMsC.EJ/I]L1u]dP\\\"]mKTu",";augaG+!^",";eCEBM,J%tEr",";fuu(M0]";";f7Y^O,!",";gNS.NfAI*G)1unE,u",";ga70BTm\"mQ2";";eD&.DgV",";f/\"WBm=cTI/",";_HEN",";aumgL3\\/WFc2/hE/9?gH@nqPK8OZ1CM@h",";c-tZAW2U_D?";";fcZ,@W.ZVPQ";";eqG6DL5iEFdlq",";fJ:[FLcO2";";fIeUKXbf9OH,0-G);8t",";d=?kPF8SQG2.PlP)kjAab-C<[^h8`J;e2jH%^5";";gWeOFdn,RQ>;2DO-#TSEdaa*@>T;O";";fQ6%CQ<%mOFm";";b21jE282XCkZ&HEf=gQCQjU2",";fcenH2",";eqJ5DM\\";";eCE<D6K=]K6_\\",";bN1-EKt8";";b_sjO3WT)Q%aM%AT3mJFCfZ1HAJY\\P'(o0Q#Lp";";gNG.";";cR@GH\"I";";c[mrBnVRj";";Z";";_4,kEJ]g#Q2";";d46iJr%X9Jp26XMKPZ*JT?Kd";";bNC9PE1`COd;C",";d=?kI;t?m";";d=?kI:[L[Y)SQh";";d4*YM2n!IR<)JROGV,-O*-JOY%DU\"^m0Y\"I\"e;?MM.%GW.Ao0d#=$,Mi1>bNgW_6Fc2!eO)T4";";b31-E0$=",";fm0",";d=7!Bm+K7OALgKEd2/9HN",";f.Y:D09EMNHU!";";g</\"Eg_7";";b<\"+EN+8@D#",";g<\\PFbY5",";d+<bKnd[$G+Er5@s2R4";";_,dp9K5/E";";cR^[OcYi_Gp82iO`g";";cmaQFc)6-FP(bT\\u:R)I<gD",";cJ%)I;k6iQ>2J!L1#:QM?";";b21jE282XCkZSFLP15CFcU]ZKo?",";c&O#LkU^3/P9QAP)RbdCKPD8ODHbBL\"_NDN1GrnQ&V5tEr";";eCE<D4Hr_",";d\"`aEikc";";g`J*F.'kpK/Sg0L3:10K)";";d\"cfE/Amh";";gWM4Jr!QMLQ%('B`",";^m?lI]TGMQ<]HLC:JZ:F(Jp=HU]<)Y:4-OI(YZ(OcG@(Ze9)hI&M.*DN'3Q`J=";";e_50KQU4JFc?",";brEoFc`#UQ%spBA;cLdBSgp",";d=?kPF6T4P*fg<";";cdgTF&ncRR:UU",";e,",";eD/0H2",";cI[kWd&G7Y`FQNF*=@^Eb0fIH:1]\"N-9Je";";bNBtG):U#@sN*NFc2(",";bE1.G*&,hH#8T",";eqG9K`";";gWJ%KSo";";flr5";";d9";";gNS.NfAG";";bE*mH!\"cuO,K-VK`",";bN0kDL8ZeNK011B5sE*EA5*t3jchPDforEZ?V(D:4.2GD?",";eqJ?Q&V2d",";d4NnG\\N(M",";bDale9Z+POFt&eOa;,`UQ9P8K)",";f@tXAW-",";b`:0F]sopEr";";d5&hF8";";fIeQAW-",";f@VHI;\"f",";d4*bM#";";g</2Q^N/:L&",";f@\\:Fc`!",";aumgDQAh=O*g",";cesR6o[!2UP=2TFj>hg0&Cr.FDNduDg.3";";cmaeG-INrKl-";";gWeHBQF",";b`:)GF<i*hO8A'N,O0nF_Gf`XD;R-Ru7";";aun,Bp3+eG+!@",";f.55Nr",";br6pNg4R+Z]C&`Mu",";b<!jLk0MuFdCmmFc=\\CQ#:_gAX:E^U1\\2#PZ_u";";auUjKE";";fQ6!P)u5cAW1s";";`k",";fm>3IXA`Rc\\I(6H%W>SO(*!fJ51H0ENb,A:M46uM1\\S";";f7kF",";fJ.aL3Z@-Eenu";";bN'hMM6\\?H$!5PDg5i1Bo[qfF*W(VEH$,C";";hWSQY^-",";eD&<@to]&Q2",";gNA8@>9J1K6)e",";gNA8@>9J1K80";";d64oPBgAr";";cRUOD?",";b_('";";g`J*F.!";";eqDQGQ",";bN3tQ&X@pH$<\\KA:\"",";flqpGl",";bN'hDMNq3";";egSnDRF3";";gX@=";";gNS@D31.";";d=HcM?",";eqG6DL2";";f.tM",";eqG2KP['\"R/";";gWeHBV^W%G5",";cms^LN6t[F.%F";";e5";";g/",";f.Y:_DD";";d4NnG\\(tVZ&k?6",";gN@uDL2";";d=I*H#C3IF,PfoO*,DfWe=rDK8+)^F`;DQ";";gWM4Jr!ZoMi.";";d5&lG]e'",";f[#CN*(\"BR</";";c-tiNg4p9QC.";";f.22KmRS";";b-",";eqGMJH",";eV/-E-Y`3Q&B_";";fQ62OHOO:";";g`G'MiEgB";";g3AEE0YNVK6_K3H2";";gS",";gEn[H=_tNOI#";";b30pFGbocKnal/LN/;rW/5AZ",";f7YCN00,";";fQ62OFm",";eUH5E2&&AFc;%";";d4NnG\\(s";";gX=JM3+&";";brF;N00NiFL?jkOE^",";f7YBO,A3LEfZ&pFc+BtXH%4[PAP9*2Kj\"j^kH`gFHU3U5'Up\\N.h";";b<!nOcYt",";b<!jLk0MuFd@3-CoNM:Ddd11L]",";f.55O'Hs_Dig''K6@";";d+lmMN*a@",";b21jE282XCkZSFLP15CFdne<Q$\\5";";eV/HB`";";b21jE282XCkY]*M/\\rK<cr_&MgC5@Du";";ehGQBnK?AI<G";";eqG6DL5B/N/ia.",";fuu1AW2E",";d+*cP)k3*Jo?WrLf\\ka",";c'$;FBFNBN;",";eLr3<g@B@K)",";dsuiEW";";g&",";eqYYF.%%",";gX:<MMQT";";g3AEK)",";cmmWEg_8D[To>VGEIi!MZ",";_+/i]/)7\\",";gWeOFdn,RQ>2IsH%Q";";eh#7Eg:ZaHN",";^m?lLi]:nMai<L7C1?0QEGCFLL,?V<Ns>bWEDhkab*DNabE?-Q&U,f";";b;4lCisK,";";eVG;K5ZihM1^JHM?",";bE11FfLRWKE",";fQ6!",";fm>3IXA`Rc\\d^/PE1BcY\\.TEF*Xg/K\"7\"[\\97",";b<!jLk0MuFdCmmFc=\\#Q#1Vg";";dZ0.=Fsn\\O)V<";";f@VH",";ga70BE";";e'KLEW";";b21jE1r,&HY]\"/H$s4kNJVe!F8",";b)ggLk0A\\P)o";";cn4\"EKp";";fJ:[FK^RHMZ";";fQMuK5H]o",";cJ'hITprRG*SPN";";bNC;DMjQtP5";";aumpOHcQ%Ld5WfBnl";";gE88AUA1";";b21jE1r,&HY]\"/H$s4kMhPu%";";d,R7";";bD^WB6JB7M0\"R";";gWY1M#";";`ls(>^M3rGp7m+KmIHD;L+:[Q#8R&DfL&@OD-2&O,]EG",";bN1/Br?)n",";dZ0.=Fsn\\O(tXm";";eq5:KPuj.Di]L=K)";";gWeJDig?-",";d+<bM0sGnCkV",";b_sjO'?U[FT";";f@\\:Fc`#TM1]_aFF*",";cms^LN6t4M0T";";^m?lLl%*@3HJ;Of\\%rIQDq8;ashZh";";g`kNH>SafZ^$D_",";d=?kLk^t<D4>WmOGE";";c[UOKlm";";gWeHBW[8@MZ";";aumgL3\\/GH#f;",";bE0kDQ8hRLl@%'L2hrh08F7d8T&>",";gX1+LN'>5F,bF$Dia",";fi",";b21jE282XCkZ&HEf=LrE+Ng<@ukSpD1%>\"M?";";gX=7G\\$",";d46iJr%X-EK'";";ga70BTmRU";";fQMh",";augl>C(:BKE",";gX=7G]e'",";g`G'Mi!=FL&",";g</\"EgZ",";ga70BTd:ZOH]";";d4BfM8E)-F,bF$Dia";";eV5IDNKorL&";";cn0eNem";";b)nYG)t@PDi]L=M/\\l)FaF",";d,ESVg36(KR%M",";a1",";dZ/VDi0e",";ehG6D?",";e_85Lk0MuFd?BoFd6n";";b`aFKlDh",";auUjKXa=rL3[usFNfB&EH=r[N+I'fgqCpkO*$)kBldd,Eg:s-",";brEpKt;f\"KK*gcML0Nl-BE&-Kj'=hfRfN9G^4\\>HB+DR[YU/jdZ9]=M1b";";f7kE",";f7YLAH",";gWeOFdn,%EfGug",";f@VHClaTj",";c-tVLl[L1Gl",";bE1!Mhc\\@H#T&";";bE*mGt3F=DZ",";fQ6%CQ<R\\OGS$tH(\"";";f.Y:]PNXEF.$^9,r<n:QEGCFLJgBfHAQ<lMhYr!1<Ig2BLU#",";f8\"cGl",";g</\"Eg`29";";c'$;FBG&qMi.";";dG)oF,SJ\"Cl*SaH&./pKhO[_^kZriDJ:A8O*3pLKl)KSBE",";egU%BnVRfNJ2e?FHpn",";fm;?AH";";eqG1DMa9tQ&gq";";f@\\:Fc`\"XH>.SSN-M9",";fuU";";g=\"<K`";";b<!jLk0MuFd@DWWfW?eE,KZ^E.e",";d+=\"AT_ukO,AdWKkcHUOT";";c&O%OcGQO@>8oCE0H]9Ll$1a";";fuu&OcYi_Gt`@#NW";";bN'lK56]iIK",";g!G/FI@=";";_+/i\\RA3H";";gWe9G\\(s",";d\"`aEW";";b21[NHT;[O8",";fR(dO-4&";";ga7:GDqr2HV0!GEr",";g`_5HYJ?";";fQ`1B`",";cdgQLl%4;d*>G",";c&O%OcF*kJU(sM",";d+=$Dj>8qX*J`=BlJa^;e:9\"AW-";";b2n(Bs!G2H#<",";g`V6I;t?m",";c&O#LqmhFF,bF$Dia";";e_8<HUW5";";fQ6!MKA";";d,I4",";gWe7G*R#jK)",";aL",";gF\",EW",";cR^[Nr",";f@VHBo.]";";c[mqH?j@FR<+XN";";f.1rNk,",";eqG9Kt7",";f.J3DM_SWOHYq";";b`Bo]NKN2DO$$'",";_OQ_";";brEoFc`\"XG\\N:cI*buQSTTm:XEf)&K8O_D<,m2'OA=MfBSD(sZ&+J",";b;S\"DgZ)QDio^-";";gX+c",";eD/0D0p#3Fo",";eV#,H$K",";ehGQBnK?AI<LM",";d4o`RqV";";d4[&FHph";";eQ";";gj@6H[;o;P*M;PH(\"";";cnF0DL6u#KQW<$";";_+$S5X8#Q";";eqG9Ko5",";eqJ7H#SQ",";d=uiEKQ32";";eqedO8",";b2:uLB",";_,LA3]K++",";d4o`LN'J9K6;uaDia",";bN'hMM6\\?H$$TQBR+1",";_+9H4$>sQ";";gWeHBVL'1B`",";d=?kK8PLq",";ap";";f.D)HN";";gX=7H2";";gNS-FcM-5";";bE1.G*&,UQ&U'NI>X;ND?",";bN0kDG4N-MhuJ1B`",";g37jDu";";g<\"nEJ\"",";g<\"nE<";";bN0hG\\MqPM2d>";";bDagG)q^",";g</\"Eg`&.MM[D",";gWA$M2n!IR:Z";";bN'hLfS)GF,c5u";";d4NnG\\(tVY`F;",";c@CaK5['$",";g`V6I:[MY",";c`",";gNSKDgHO",";bN'hMM6\\?H#s",";bMsnHtAC\\Kj/M9E/09\\",";eM)2Lk3Ls";";d+*m@>9n_O8";";b2aWAVH;'",";b`'oP'scTN/;t>I,(KQR>?1",";br6pL2W-#6#DKrH'![",";gX1+LN!";";dZ0.=Fp";";d\"`a8pPE.>]5C/F8";";b<!lJoI-4",";g>HkM0<I\"MF<>:";";b21jE282XCkZ&HEf=p[G]e<",";g!29EN+f",";br@(O-#ckFP)IfGD_K!B8Cj",";g3AEE0YNVK6_K3HA_";";b21jE282XCkZV<IVb-tRtPlpKoH";";d46iJr%X.I;Y4V=H/Mc";";d=I*H#C3IF,PfoO*,Df";";gWA!";";fuu4H$3/<H>.F";";tUAu#s+4A64Xl/gD;Q_))4r&;5NJk5l",";brEoFc`#UQ%spBA;cUrF`@",";cnF0DL68<G)q4";";b<!jLk0MuFd?iTC&";";b`4+BmG%pCPdmi`-?6<F!u%!DM=s7DforEZ>X\\_NdYek";";g`G'Mc4eIFG'",";fQAiF-UC+9oG-c@r@\\",";eD),DNBQlM2d>";";fJ:[FJX/)KR%6B",";d\"!TL]",";eq>7K51",";g`_4Oo";";eLE9DKnrrN.C",";gN@uFT";";d+=\"AT_uJX,iKfEr";";gWeHBWmU",";dZ0.=FsnbWKqmM",";bE0kDG4ZC5\"^NjDu";";gWA$MZ",";c.7UPF6H1M3+!@KmTt;R;e1SH?0";";cIUXOGo03DKl";";d0",";eq>7K57H*";";fIeUK6_e";";fJ:jH#<";";eD)F";";eM)0Gtj?7Gl"}
            S = A()
            T = A()
            G = "ipairs"
            _U.u_S = J
            _U.fn36 = _F.fn_36
            R1 = {1,534}
            J1 = {M[G]({{1,672};R1;{535;672}})}
            G = J1[1]
            _ = J1[2]
            M1 = G
            K = J1[3]
            _s = 863
        elseif _s == 863 then
            K,R1 = M1(_,K)
            if K then _s = 828 else _s = 1735 end
        elseif _s == 828 then
            _s = 3
        elseif _s == 1735 then
            _ = _U.u_S
            M1 = _F.fn_177
            J = _F.fn_178
            J1 = J
            B1 = #_
            G1 = 1
            O1 = G1<0
            H1 = 1-G1
            _s = 1473
        elseif _s == 3 then
            if R1[1]<R1[2] then _s = 962 else _s = 1400 end
        elseif _s == 1473 then
            H1 = H1+G1
            if (O1 and (H1>=B1)) or (not O1 and (H1<=B1)) then _s = 1556 else _s = 518 end
        elseif _s == 962 then
            H1 = R1[1]
            B1 = _U.u_S
            G1 = R1[2]
            C1 = _U.u_S[R1[1]]
            T1 = R1[1]+1
            S1 = R1[2]-1
            _U.u_S[H1] = _U.u_S[R1[2]]
            B1[G1] = C1
            R1[1] = T1
            R1[2] = S1
            _s = 3
        elseif _s == 1400 then
            _s = 863
        elseif _s == 1556 then
            R1 = H1
            Y1 = _[R1]
            J = type(Y1)=="string"
            if J then _s = 151 else _s = 426 end
        elseif _s == 518 then
            _ = A()
            _U.fn47 = J
            J1 = 20000
            R1 = 1
            H1 = R1<0
            M1 = 1-R1
            _s = 724
        elseif _s == 151 then
            I1 = M1(Y1)
            C1 = string.sub(I1,1,1)
            T1 = string.sub(I1,2)
            if C1=="N" then _s = 1903 else _s = 121 end
        elseif _s == 426 then
            _s = 1473
        elseif _s == 724 then
            M1 = M1+R1
            if (H1 and (M1>=J1)) or (not H1 and (M1<=J1)) then _s = 1231 else _s = 173 end
        elseif _s == 1903 then
            J = J1(T1)
            _[R1] = J
            _s = 941
        elseif _s == 121 then
            J = T1
            _[R1] = J
            _s = 941
        elseif _s == 1231 then
            pcall(_F.fn_44)
            _s = 724
        elseif _s == 173 then
            coroutine[_U.fn36(8681)](_F.fn_5)()
            if a9380 then _s = 817 else _s = 60 end
        elseif _s == 941 then
            _s = 426
        elseif _s == 817 then
            error(_U.fn36(8350))
            _s = 1520
        elseif _s == 60 then
            K = v2354
            if v2354 then _s = 1202 else _s = 640 end
        elseif _s == 1520 then
            if true then _s = 1310 else _s = 441 end
        elseif _s == 1202 then
            K = (v2354==z937597)
            _s = 640
        elseif _s == 640 then
            if K then _s = 1973 else _s = 1296 end
        elseif _s == 1310 then
            _s = 1520
        elseif _s == 441 then
            _s = 60
        elseif _s == 1973 then
            error(_U.fn36(8350))
            _s = 1058
        elseif _s == 1296 then
            J = string[_U.fn36(8244)]
            K = A()
            _U.u_K = J
            J = string[_U.fn36(8545)]
            M1 = A()
            _U.u_M1 = J
            J = bit32[_U.fn36(8526)]
            J1 = A()
            _U.u_J1 = J
            H1 = A()
            R1 = A()
            _U.u_R1 = {58;65,200,193;165;36,231;76;73;3,140;138,39,234;114,69}
            _U.u_H1 = {}
            N(K)
            _U.fn47 = _F.fn_47
            N(R1)
            N(H1)
            N(M1)
            N(J1)
            print(_U.fn47(_U.fn36(8825)))
            J1 = {_U.fn47(_U.fn36(8620))}
            M1 = A()
            _U.u_M1 = game:GetService(table.unpack(J1))
            if not pcall(_F.fn_48) then _s = 934 else _s = 894 end
        elseif _s == 1058 then
            if true then _s = 759 else _s = 1475 end
        elseif _s == 934 then
            error(_U.fn47(_U.fn36(8705)),0)
            _s = 894
        elseif _s == 894 then
            J1 = game:GetService(_U.fn47(_U.fn36(8429)))
            if typeof(J1[_U.fn47(_U.fn36(8230))])~=_U.fn47(_U.fn36(8300)) then _s = 472 else _s = 1354 end
        elseif _s == 759 then
            _s = 1058
        elseif _s == 1475 then
            _s = 1296
        elseif _s == 472 then
            error(_U.fn47(_U.fn36(8705)),0)
            _s = 1354
        elseif _s == 1354 then
            H1 = J1[_U.fn47(_U.fn36(8230))]:Connect(_F.fn_49)
            if typeof(H1)~=_U.fn47(_U.fn36(8254)) then _s = 692 else _s = 1746 end
        elseif _s == 692 then
            error(_U.fn47(_U.fn36(8705)),0)
            _s = 1746
        elseif _s == 1746 then
            H1:Disconnect()
            if H1[_U.fn47(_U.fn36(8857))]~=false then _s = 220 else _s = 1261 end
        elseif _s == 220 then
            error(_U.fn47(_U.fn36(8705)),0)
            _s = 1261
        elseif _s == 1261 then
            B1 = game:GetService(_U.fn47(_U.fn36(8811)))
            if type(B1:GetAllBoundActionInfo())~=_U.fn47(_U.fn36(8585)) then _s = 1432 else _s = 1665 end
        elseif _s == 1432 then
            error(_U.fn47(_U.fn36(8705)),0)
            _s = 1665
        elseif _s == 1665 then
            B1:BindAction(_U.fn47(_U.fn36(8284)),_F.fn_175,false,Enum[_U.fn47(_U.fn36(8690))][_U.fn47(_U.fn36(8675))])
            O1 = B1:GetAllBoundActionInfo()
            if O1[_U.fn47(_U.fn36(8284))]==nil then _s = 861 else _s = 1769 end
        elseif _s == 861 then
            error(_U.fn47(_U.fn36(8705)),0)
            _s = 1769
        elseif _s == 1769 then
            if type(O1[_U.fn47(_U.fn36(8284))][_U.fn47(_U.fn36(8714))])~=_U.fn47(_U.fn36(8585)) then _s = 1690 else _s = 1766 end
        elseif _s == 1690 then
            error(_U.fn47(_U.fn36(8705)),0)
            _s = 1766
        elseif _s == 1766 then
            J = O1[_U.fn47(_U.fn36(8284))][_U.fn47(_U.fn36(8714))][1]~=Enum[_U.fn47(_U.fn36(8690))][_U.fn47(_U.fn36(8675))]
            if J then _s = 566 else _s = 112 end
        elseif _s == 566 then
            error(_U.fn47(_U.fn36(8705)),0)
            _s = 112
        elseif _s == 112 then
            B1:UnbindAction(_U.fn47(_U.fn36(8284)))
            Y1 = OverlapParams[_U.fn47(_U.fn36(8599))]()
            if typeof(Y1)~=_U.fn47(_U.fn36(8807)) then _s = 1578 else _s = 1873 end
        elseif _s == 1578 then
            error(_U.fn47(_U.fn36(8705)),0)
            _s = 1873
        elseif _s == 1873 then
            if Y1[_U.fn47(_U.fn36(8223))]~=0 then _s = 623 else _s = 16 end
        elseif _s == 623 then
            error(_U.fn47(_U.fn36(8705)),0)
            _s = 16
        elseif _s == 16 then
            if Y1[_U.fn47(_U.fn36(8573))]~=Enum[_U.fn47(_U.fn36(8334))][_U.fn47(_U.fn36(8536))] then _s = 43 else _s = 147 end
        elseif _s == 43 then
            error(_U.fn47(_U.fn36(8705)),0)
            _s = 147
        elseif _s == 147 then
            T1 = _U.fn47(_U.fn36(8223))
            Y1[T1] = 10
            if Y1[_U.fn47(_U.fn36(8223))]~=10 then _s = 1399 else _s = 1775 end
        elseif _s == 1399 then
            error(_U.fn47(_U.fn36(8705)),0)
            _s = 1775
        elseif _s == 1775 then
            T1 = Y1[_U.fn47(_U.fn36(8377))]
            if type(T1)~=_U.fn47(_U.fn36(8585)) then _s = 1610 else _s = 1476 end
        elseif _s == 1610 then
            error(_U.fn47(_U.fn36(8705)),0)
            _s = 1476
        elseif _s == 1476 then
            if #T1~=0 then _s = 1557 else _s = 1982 end
        elseif _s == 1557 then
            error(_U.fn47(_U.fn36(8705)),0)
            _s = 1982
        elseif _s == 1982 then
            S1 = A()
            _U.u_S1 = 0
            A1 = game:GetService(_U.fn47(_U.fn36(8769)))[_U.fn47(_U.fn36(8297))]:Connect(_F.fn_185)
            _s = 289
        elseif _s == 289 then
            task[_U.fn47(_U.fn36(8841))]()
            if _U.u_S1>=2 then _s = 1844 else _s = 289 end
        elseif _s == 1844 then
            _1 = A()
            _U.u__1 = A1:Disconnect()
            E1 = {pcall(_F.fn_181)}
            J = not E1[1]
            if J then _s = 762 else _s = 639 end
        elseif _s == 762 then
            _U.u__1 = true
            _s = 639
        elseif _s == 639 then
            if _U.u__1 then _s = 1118 else _s = 1801 end
        elseif _s == 1118 then
            G = {}
            task[_U.fn47(_U.fn36(8656))](math[_U.fn47(_U.fn36(8307))](6,7),_F.fn_42)
            _s = nil
        elseif _s == 1801 then
            U1 = _U.fn47
            Z1 = _U.fn36
            D1[1] = 986681+-977827
            V1 = {Z1(D1[1])}
            P1 = {U1(table.unpack(V1))}
            U1 = game.HttpGet
            L1 = {U1(game,table.unpack(P1))}
            E1 = loadstring(table.unpack(L1))
            X1 = E1()
            E1 = A()
            _U.u_E1 = X1
            X1 = _U.u_E1
            U1 = _U.fn47
            Z1 = _U.fn36
            D1[2] = 187952- -403834
            D1[1] = D1[2]+-583490
            V1 = {Z1(D1[1])}
            P1 = U1(table.unpack(V1))
            U1 = _U.fn47
            V1 = _U.fn36
            D1[2] = 1239040851%15296693
            D1[1] = {V1(D1[2])}
            Z1 = U1(table.unpack(D1[1]))
            U1 = _U.fn47
            D1[1] = _U.fn36
            D1[7] = -204633+11431046
            D1[5] = 872065751%D1[7]
            D1[3] = 228967096%D1[5]
            D1[2] = {D1[1](D1[3])}
            V1 = U1(table.unpack(D1[2]))
            U1 = _U.u_E1
            D1[3] = _U.fn47
            D1[5] = _U.fn36
            D1[9] = -44493-973667
            D1[7] = -1009700-D1[9]
            D1[6] = {D1[5](D1[7])}
            D1[4] = D1[3](table.unpack(D1[6]))
            D1[5] = _U.fn47
            D1[7] = _U.fn36
            D1[9] = 801769-793451
            D1[8] = {D1[7](D1[9])}
            D1[6] = D1[5](table.unpack(D1[8]))
            D1[8] = _U.fn47
            D1[10] = _U.fn36
            D1[13] = 450952-894238
            D1[12] = D1[13]+451529
            D1[11] = {D1[10](D1[12])}
            D1[9] = D1[8](table.unpack(D1[11]))
            D1[5] = Color3[D1[9]]
            D1[8] = _U.fn47
            D1[10] = _U.fn36
            D1[12] = 1442624102%13114689
            D1[11] = {D1[10](D1[12])}
            D1[9] = {D1[8](table.unpack(D1[11]))}
            D1[7] = D1[5](table.unpack(D1[9]))
            D1[5] = _U.fn47
            D1[9] = _U.fn36
            D1[11] = -423427- -432240
            D1[10] = {D1[9](D1[11])}
            D1[8] = D1[5](table.unpack(D1[10]))
            D1[9] = 118159+-95641
            D1[5] = D1[9]+-22518
            D1[3] = {[D1[6]]=D1[7];[D1[8]]=D1[5]}
            D1[5] = _U.fn47
            D1[7] = _U.fn36
            D1[9] = -749038+757842
            D1[8] = {D1[7](D1[9])}
            D1[6] = D1[5](table.unpack(D1[8]))
            D1[7] = _U.fn47
            D1[9] = _U.fn36
            D1[11] = -927169- -935487
            D1[10] = {D1[9](D1[11])}
            D1[8] = D1[7](table.unpack(D1[10]))
            D1[10] = _U.fn47
            D1[12] = _U.fn36
            D1[16] = 1613491-611699
            D1[14] = -993549+D1[16]
            D1[13] = {D1[12](D1[14])}
            D1[11] = D1[10](table.unpack(D1[13]))
            D1[7] = Color3[D1[11]]
            D1[10] = _U.fn47
            D1[12] = _U.fn36
            D1[14] = -204576- -212935
            D1[13] = {D1[12](D1[14])}
            D1[11] = {D1[10](table.unpack(D1[13]))}
            D1[9] = D1[7](table.unpack(D1[11]))
            D1[7] = _U.fn47
            D1[11] = _U.fn36
            D1[18] = 212283896264%947745685
            D1[17] = D1[18]%7374718
            D1[15] = 843055+D1[17]
            D1[13] = 871191-D1[15]
            D1[12] = {D1[11](D1[13])}
            D1[10] = D1[7](table.unpack(D1[12]))
            D1[11] = 293368+38047
            D1[14] = 38093533803%529188905
            D1[13] = D1[14]-426619
            D1[12] = D1[13]%2576057
            D1[7] = D1[11]-D1[12]
            D1[5] = {[D1[8]]=D1[9],[D1[10]]=D1[7]}
            D1[2] = {[D1[4]]=D1[3];[D1[6]]=D1[5]}
            D1[4] = _U.fn47
            D1[6] = _U.fn36
            D1[8] = -137860- -146557
            D1[7] = {D1[6](D1[8])}
            D1[5] = D1[4](table.unpack(D1[7]))
            D1[4] = -253371- -253461
            D1[3] = {[D1[5]]=D1[4]}
            D1[1] = U1.Gradient
            D1[1] = D1[1](U1,D1[2],D1[3])
            U1 = _U.fn47
            D1[3] = _U.fn36
            D1[12] = -865501- -51150
            D1[13] = 969421- -346265
            D1[11] = D1[12]+D1[13]
            D1[9] = 251022551073-D1[11]
            D1[8] = D1[9]%1976676534
            D1[7] = D1[8]%25583996
            D1[5] = 624073408%D1[7]
            D1[4] = {D1[3](D1[5])}
            D1[2] = U1(table.unpack(D1[4]))
            U1 = _U.u_E1
            D1[5] = _U.fn47
            D1[7] = _U.fn36
            D1[12] = -1646766- -263500
            D1[10] = 934442+D1[12]
            D1[9] = D1[10]+457284
            D1[8] = {D1[7](D1[9])}
            D1[6] = D1[5](table.unpack(D1[8]))
            D1[7] = _U.fn47
            D1[9] = _U.fn36
            D1[14] = 2381518156- -992150
            D1[15] = 4570783614%20526722
            D1[13] = D1[14]%D1[15]
            D1[11] = 89864-D1[13]
            D1[10] = {D1[9](D1[11])}
            D1[8] = D1[7](table.unpack(D1[10]))
            D1[10] = _U.fn47
            D1[12] = _U.fn36
            D1[19] = -866669+1634097
            D1[17] = -367549-D1[19]
            D1[15] = 1027976+D1[17]
            D1[14] = D1[15]- -115244
            D1[13] = {D1[12](D1[14])}
            D1[11] = D1[10](table.unpack(D1[13]))
            D1[7] = Color3[D1[11]]
            D1[10] = _U.fn47
            D1[12] = _U.fn36
            D1[14] = -622780+631190
            D1[13] = {D1[12](D1[14])}
            D1[11] = {D1[10](table.unpack(D1[13]))}
            D1[9] = D1[7](table.unpack(D1[11]))
            D1[7] = _U.fn47
            D1[11] = _U.fn36
            D1[14] = 563255106-240293
            D1[15] = 2883809124%12195674
            D1[13] = D1[14]%D1[15]
            D1[12] = {D1[11](D1[13])}
            D1[10] = D1[7](table.unpack(D1[12]))
            D1[7] = 1538723346%10539201
            D1[5] = {[D1[8]]=D1[9];[D1[10]]=D1[7]}
            D1[7] = _U.fn47
            D1[9] = _U.fn36
            D1[11] = 491137+-482333
            D1[10] = {D1[9](D1[11])}
            D1[8] = D1[7](table.unpack(D1[10]))
            D1[9] = _U.fn47
            D1[11] = _U.fn36
            D1[13] = -736245- -744563
            D1[12] = {D1[11](D1[13])}
            D1[10] = D1[9](table.unpack(D1[12]))
            D1[12] = _U.fn47
            D1[14] = _U.fn36
            D1[22] = 978379+-1429030
            D1[20] = -1398244-D1[22]
            D1[18] = 683661+D1[20]
            D1[16] = 272175+D1[18]
            D1[15] = {D1[14](D1[16])}
            D1[13] = D1[12](table.unpack(D1[15]))
            D1[9] = Color3[D1[13]]
            D1[12] = _U.fn47
            D1[14] = _U.fn36
            D1[20] = 420324344%15573788
            D1[18] = -333640+D1[20]
            D1[16] = 1205785591%D1[18]
            D1[15] = {D1[14](D1[16])}
            D1[13] = {D1[12](table.unpack(D1[15]))}
            D1[11] = D1[9](table.unpack(D1[13]))
            D1[9] = _U.fn47
            D1[13] = _U.fn36
            D1[15] = 827218+-818405
            D1[14] = {D1[13](D1[15])}
            D1[12] = D1[9](table.unpack(D1[14]))
            D1[14] = 60910853%6011493
            D1[9] = -795923+D1[14]
            D1[7] = {[D1[10]]=D1[11],[D1[12]]=D1[9]}
            D1[4] = {[D1[6]]=D1[5],[D1[8]]=D1[7]}
            D1[6] = _U.fn47
            D1[8] = _U.fn36
            D1[10] = -175096+183793
            D1[9] = {D1[8](D1[10])}
            D1[7] = D1[6](table.unpack(D1[9]))
            D1[6] = -862125+862215
            D1[5] = {[D1[7]]=D1[6]}
            D1[3] = U1.Gradient
            D1[3] = D1[3](U1,D1[4],D1[5])
            U1 = _U.fn47
            D1[5] = _U.fn36
            D1[7] = 5373184%5364782
            D1[6] = {D1[5](D1[7])}
            D1[4] = U1(table.unpack(D1[6]))
            D1[6] = _U.fn47
            D1[8] = _U.fn36
            D1[11] = 1767580774%14133869
            D1[10] = D1[11]-838906
            D1[9] = {D1[8](D1[10])}
            D1[7] = D1[6](table.unpack(D1[9]))
            U1 = Color3[D1[7]]
            D1[6] = _U.fn47
            D1[8] = _U.fn36
            D1[11] = -1006639+2356326870
            D1[12] = 11394763-926710
            D1[10] = D1[11]%D1[12]
            D1[9] = {D1[8](D1[10])}
            D1[7] = {D1[6](table.unpack(D1[9]))}
            D1[5] = U1(table.unpack(D1[7]))
            U1 = _U.fn47
            D1[7] = _U.fn36
            D1[9] = 718253-709997
            D1[8] = {D1[7](D1[9])}
            D1[6] = U1(table.unpack(D1[8]))
            D1[8] = _U.fn47
            D1[10] = _U.fn36
            D1[12] = 151849-143606
            D1[11] = {D1[10](D1[12])}
            D1[9] = D1[8](table.unpack(D1[11]))
            U1 = Color3[D1[9]]
            D1[8] = _U.fn47
            D1[10] = _U.fn36
            D1[16] = 159133+-677882
            D1[14] = 309959380-D1[16]
            D1[15] = 852122-480915
            D1[13] = D1[14]-D1[15]
            D1[12] = D1[13]%2500791
            D1[11] = {D1[10](D1[12])}
            D1[9] = {D1[8](table.unpack(D1[11]))}
            D1[7] = U1(table.unpack(D1[9]))
            U1 = _U.fn47
            D1[9] = _U.fn36
            D1[12] = -677249+1149458626
            D1[11] = D1[12]%15316968
            D1[10] = {D1[9](D1[11])}
            D1[8] = U1(table.unpack(D1[10]))
            D1[10] = _U.fn47
            D1[12] = _U.fn36
            D1[14] = 1767179398%9252205
            D1[13] = {D1[12](D1[14])}
            D1[11] = D1[10](table.unpack(D1[13]))
            U1 = Color3[D1[11]]
            D1[10] = _U.fn47
            D1[12] = _U.fn36
            D1[14] = -933526- -941807
            D1[13] = {D1[12](D1[14])}
            D1[11] = {D1[10](table.unpack(D1[13]))}
            D1[9] = U1(table.unpack(D1[11]))
            U1 = _U.fn47
            D1[11] = _U.fn36
            D1[13] = 1042200034%10970438
            D1[12] = {D1[11](D1[13])}
            D1[10] = U1(table.unpack(D1[12]))
            D1[12] = _U.fn47
            D1[14] = _U.fn36
            D1[22] = 56707-194192
            D1[24] = -432607-529470
            D1[23] = D1[24]+977972
            D1[21] = D1[22]-D1[23]
            D1[20] = D1[21]+899699
            D1[21] = 627653-694044
            D1[19] = D1[20]+D1[21]
            D1[18] = D1[19]+-1341983
            D1[20] = 703059830%7388421
            D1[19] = D1[20]- -473255
            D1[17] = D1[18]+D1[19]
            D1[16] = D1[17]-962792
            D1[15] = {D1[14](D1[16])}
            D1[13] = D1[12](table.unpack(D1[15]))
            U1 = Color3[D1[13]]
            D1[12] = _U.fn47
            D1[14] = _U.fn36
            D1[16] = -680406+689075
            D1[15] = {D1[14](D1[16])}
            D1[13] = {D1[12](table.unpack(D1[15]))}
            D1[11] = U1(table.unpack(D1[13]))
            U1 = _U.fn47
            D1[13] = _U.fn36
            D1[21] = -876079+1268895
            D1[19] = 726385-D1[21]
            D1[17] = 710852+D1[19]
            D1[15] = 1053106-D1[17]
            D1[14] = {D1[13](D1[15])}
            D1[12] = U1(table.unpack(D1[14]))
            D1[14] = _U.fn47
            D1[16] = _U.fn36
            D1[18] = -178029- -186272
            D1[17] = {D1[16](D1[18])}
            D1[15] = D1[14](table.unpack(D1[17]))
            U1 = Color3[D1[15]]
            D1[14] = _U.fn47
            D1[16] = _U.fn36
            D1[18] = -595934+604597
            D1[17] = {D1[16](D1[18])}
            D1[15] = {D1[14](table.unpack(D1[17]))}
            D1[13] = U1(table.unpack(D1[15]))
            U1 = _U.fn47
            D1[15] = _U.fn36
            D1[17] = 126575734%7910454
            D1[16] = {D1[15](D1[17])}
            D1[14] = U1(table.unpack(D1[16]))
            D1[16] = _U.fn47
            D1[18] = _U.fn36
            D1[20] = -856412+864655
            D1[19] = {D1[18](D1[20])}
            D1[17] = D1[16](table.unpack(D1[19]))
            U1 = Color3[D1[17]]
            D1[16] = _U.fn47
            D1[18] = _U.fn36
            D1[20] = -527258+535790
            D1[19] = {D1[18](D1[20])}
            D1[17] = {D1[16](table.unpack(D1[19]))}
            D1[15] = U1(table.unpack(D1[17]))
            U1 = _U.fn47
            D1[17] = _U.fn36
            D1[23] = 203818097%1142119
            D1[21] = -47991-D1[23]
            D1[20] = D1[21]+-234218
            D1[19] = D1[20]- -811409
            D1[18] = {D1[17](D1[19])}
            D1[16] = U1(table.unpack(D1[18]))
            D1[18] = _U.fn47
            D1[20] = _U.fn36
            D1[22] = 938691-930448
            D1[21] = {D1[20](D1[22])}
            D1[19] = D1[18](table.unpack(D1[21]))
            U1 = Color3[D1[19]]
            D1[18] = _U.fn47
            D1[20] = _U.fn36
            D1[23] = -471858+-136973
            D1[22] = D1[23]- -617503
            D1[21] = {D1[20](D1[22])}
            D1[19] = {D1[18](table.unpack(D1[21]))}
            D1[17] = U1(table.unpack(D1[19]))
            U1 = _U.fn47
            D1[19] = _U.fn36
            D1[23] = 514589- -213562
            D1[21] = 736408-D1[23]
            D1[20] = {D1[19](D1[21])}
            D1[18] = U1(table.unpack(D1[20]))
            D1[20] = _U.fn47
            D1[22] = _U.fn36
            D1[24] = -938439- -946682
            D1[23] = {D1[22](D1[24])}
            D1[21] = D1[20](table.unpack(D1[23]))
            U1 = Color3[D1[21]]
            D1[20] = _U.fn47
            D1[22] = _U.fn36
            D1[25] = -871000+1242468
            D1[24] = D1[25]+-362796
            D1[23] = {D1[22](D1[24])}
            D1[21] = {D1[20](table.unpack(D1[23]))}
            D1[19] = U1(table.unpack(D1[21]))
            U1 = _U.fn47
            D1[21] = _U.fn36
            D1[23] = 1527028556%8165882
            D1[22] = {D1[21](D1[23])}
            D1[20] = U1(table.unpack(D1[22]))
            D1[22] = _U.fn47
            D1[24] = _U.fn36
            D1[27] = 1457254724%14010988
            D1[26] = D1[27]+-103729
            D1[25] = {D1[24](D1[26])}
            D1[23] = D1[22](table.unpack(D1[25]))
            U1 = Color3[D1[23]]
            D1[22] = _U.fn47
            D1[24] = _U.fn36
            D1[27] = 1032725+999265843
            D1[31] = -216348+-1304858
            D1[29] = 525486+D1[31]
            D1[30] = 6733505374%28220067
            D1[28] = D1[29]+D1[30]
            D1[26] = D1[27]%D1[28]
            D1[25] = {D1[24](D1[26])}
            D1[23] = {D1[22](table.unpack(D1[25]))}
            D1[21] = U1(table.unpack(D1[23]))
            U1 = _U.fn47
            D1[23] = _U.fn36
            D1[26] = -831591+9836
            D1[25] = D1[26]- -830421
            D1[24] = {D1[23](D1[25])}
            D1[22] = U1(table.unpack(D1[24]))
            D1[24] = _U.fn47
            D1[26] = _U.fn36
            D1[31] = 1941894-995972
            D1[32] = 1542398649%14826355
            D1[30] = D1[31]-D1[32]
            D1[28] = 496436-D1[30]
            D1[27] = {D1[26](D1[28])}
            D1[25] = D1[24](table.unpack(D1[27]))
            U1 = Color3[D1[25]]
            D1[24] = _U.fn47
            D1[26] = _U.fn36
            D1[28] = -369115- -377739
            D1[27] = {D1[26](D1[28])}
            D1[25] = {D1[24](table.unpack(D1[27]))}
            D1[23] = U1(table.unpack(D1[25]))
            U1 = _U.fn47
            D1[25] = _U.fn36
            D1[27] = 804828+-796116
            D1[26] = {D1[25](D1[27])}
            D1[24] = U1(table.unpack(D1[26]))
            D1[26] = _U.fn47
            D1[28] = _U.fn36
            D1[30] = 661314-653071
            D1[29] = {D1[28](D1[30])}
            D1[27] = D1[26](table.unpack(D1[29]))
            U1 = Color3[D1[27]]
            D1[26] = _U.fn47
            D1[28] = _U.fn36
            D1[33] = 2863167297%13569382
            D1[31] = -628640+D1[33]
            D1[30] = D1[31]+609203
            D1[29] = {D1[28](D1[30])}
            D1[27] = {D1[26](table.unpack(D1[29]))}
            D1[25] = U1(table.unpack(D1[27]))
            U1 = _U.fn47
            D1[27] = _U.fn36
            D1[29] = -450955+459446
            D1[28] = {D1[27](D1[29])}
            D1[26] = U1(table.unpack(D1[28]))
            D1[27] = _U.fn47
            D1[29] = _U.fn36
            D1[33] = -110729+-644424
            D1[31] = 763934+D1[33]
            D1[30] = {D1[29](D1[31])}
            D1[28] = D1[27](table.unpack(D1[30]))
            D1[30] = _U.fn47
            D1[32] = _U.fn36
            D1[38] = -984001- -189919
            D1[37] = D1[38]+151228
            D1[36] = D1[37]+125700
            D1[34] = 525397+D1[36]
            D1[33] = {D1[32](D1[34])}
            D1[31] = D1[30](table.unpack(D1[33]))
            D1[27] = Color3[D1[31]]
            D1[30] = _U.fn47
            D1[32] = _U.fn36
            D1[35] = 3715752653%20314564
            D1[34] = D1[35]%451067
            D1[33] = {D1[32](D1[34])}
            D1[31] = {D1[30](table.unpack(D1[33]))}
            D1[29] = D1[27](table.unpack(D1[31]))
            D1[27] = _U.fn47
            D1[31] = _U.fn36
            D1[34] = 179707151%2301912
            D1[33] = D1[34]+-149218
            D1[32] = {D1[31](D1[33])}
            D1[30] = D1[27](table.unpack(D1[32]))
            L1 = {[P1]=Z1;[V1]=D1[1],[D1[2]]=D1[3];[D1[4]]=D1[5];[D1[6]]=D1[7];[D1[8]]=D1[9],[D1[10]]=D1[11];[D1[12]]=D1[13];[D1[14]]=D1[15],[D1[16]]=D1[17],[D1[18]]=D1[19];[D1[20]]=D1[21];[D1[22]]=D1[23],[D1[24]]=D1[25];[D1[26]]=0.96;[D1[28]]=D1[29],[D1[30]]=0.97}
            W1 = X1.AddTheme
            W1 = W1(X1,L1)
            X1 = _U.u_E1
            L1 = _U.fn47
            P1 = _U.fn36
            V1 = 742853718%2971380
            W1 = X1.SetTheme
            Z1 = {P1(V1)}
            U1 = {L1(table.unpack(Z1))}
            W1 = W1(X1,table.unpack(U1))
            L1 = _U.fn47
            P1 = _U.fn36
            V1 = -695424+703671
            Z1 = {P1(V1)}
            U1 = L1(table.unpack(Z1))
            X1 = _G[U1]
            if X1 then _s = 579 else _s = 345 end
        elseif _s == 579 then
            pcall(_G[_U.fn47(_U.fn36(8247))])
            _s = 345
        elseif _s == 345 then
            L1 = _U.fn47(_U.fn36(8514))
            X1[L1] = false
            W1 = game:GetService(_U.fn47(_U.fn36(8273)))
            X1 = A()
            _U.u_X1 = W1
            L1 = game:GetService(_U.fn47(_U.fn36(8850)))
            U1 = game:GetService(_U.fn47(_U.fn36(8769)))
            W1 = A()
            _U.u_W1 = U1
            P1 = game:GetService(_U.fn47(_U.fn36(8358)))
            U1 = A()
            _U.u_U1 = P1
            Z1 = game:GetService(_U.fn47(_U.fn36(8808)))
            P1 = A()
            _U.u_P1 = Z1
            V1 = game:GetService(_U.fn47(_U.fn36(8361)))
            Z1 = A()
            _U.u_Z1 = V1
            D1[1] = game:GetService(_U.fn47(_U.fn36(8551)))
            V1 = A()
            _U.u_V1 = D1[1]
            D1[2] = game:GetService(_U.fn47(_U.fn36(8304)))
            D1[1] = A()
            _U.u_D11 = D1[2]
            D1[3] = game:GetService(_U.fn47(_U.fn36(8646)))
            D1[2] = A()
            _U.u_D12 = D1[3]
            if not game:IsLoaded() then _s = 1287 else _s = 1269 end
        elseif _s == 1287 then
            game[_U.fn47(_U.fn36(8269))]:Wait()
            _s = 1269
        elseif _s == 1269 then
            D1[3] = _U.u_X1[_U.fn47(_U.fn36(8633))]
            D1[4] = A()
            _U.u_D14 = D1[3]
            _s = 1629
        elseif _s == 1629 then
            if not _U.u_D14 then _s = 541 else _s = 709 end
        elseif _s == 541 then
            task[_U.fn47(_U.fn36(8841))](0.1)
            _U.u_D14 = _U.u_X1[_U.fn47(_U.fn36(8633))]
            _s = 1629
        elseif _s == 709 then
            D1[6] = _U.u_D14
            D1[8] = _U.fn47(_U.fn36(8417))
            D1[7] = A()
            D1[5] = D1[6][D1[8]]
            D1[6] = A()
            _U.u_D16 = D1[5]
            _U.u_D17 = nil
            D1[11] = {pcall(_F.fn_28)}
            D1[8] = D1[11][1]
            D1[9] = D1[11][2]
            D1[12] = J
            D1[13] = D1[8]
            D1[10] = J
            D1[14] = J
            if D1[8] then _s = 1872 else _s = 1391 end
        elseif _s == 1872 then
            D1[13] = (type(D1[9])==_U.fn47(_U.fn36(8585)))
            _s = 1391
        elseif _s == 1391 then
            D1[11] = D1[13]
            if D1[13] then _s = 1317 else _s = 1883 end
        elseif _s == 1317 then
            D1[11] = D1[9]
            _s = 1883
        elseif _s == 1883 then
            D1[5] = D1[11]
            if D1[11] then _s = 1918 else _s = 1772 end
        elseif _s == 1918 then
            _U.u_D17 = D1[5]
            J = D1[10]
            _U.fn47(_U.fn36(8702))
            D1[14] = _U.u_D17
            D1[12] = J
            D1[13] = D1[14][_U.fn47(_U.fn36(8702))]
            D1[11] = D1[13]
            if D1[13] then _s = 479 else _s = 1496 end
        elseif _s == 1772 then
            D1[5] = _G
            _s = 1918
        elseif _s == 479 then
            J = D1[12]
            D1[8][D1[10]] = (D1[11]+1)
            D1[8] = _U.u_D17[_U.fn47(_U.fn36(8702))]
            D1[9] = A()
            _U.u_D19 = D1[8]
            D1[8] = A()
            _U.fn22 = _F.fn_22
            if _U.u_D17[_U.fn47(_U.fn36(8542))] then _s = 152 else _s = 929 end
        elseif _s == 1496 then
            D1[11] = 0
            _s = 479
        elseif _s == 152 then
            D1[14] = _U.u_D17[_U.fn47(_U.fn36(8542))]
            D1[15] = {ipairs(D1[14])}
            D1[11] = D1[15][1]
            D1[12] = D1[15][2]
            D1[13] = D1[15][3]
            _s = 1312
        elseif _s == 929 then
            D1[10] = _U.u_D17
            D1[12] = _U.fn47(_U.fn36(8542))
            D1[11] = A()
            _U.u_D111 = nil
            D1[10] = L1:WaitForChild(_U.fn47(_U.fn36(8744)),30)
            D1[13] = J
            D1[12] = D1[10]
            if D1[10] then _s = 1574 else _s = 911 end
        elseif _s == 1312 then
            D1[11](D1[12],D1[13])
            if D1[13] then _s = 1487 else _s = 409 end
        elseif _s == 1574 then
            D1[12] = D1[10]:WaitForChild(_U.fn47(_U.fn36(8238)),30)
            _s = 911
        elseif _s == 911 then
            J = D1[13]
            D1[14] = os[_U.fn47(_U.fn36(8826))]()
            _s = 892
        elseif _s == 1487 then
            D1[15] = A()
            I[D1[15]] = D1[14]
            D1[14] = N(D1[15])
            pcall(_F.fn_165)
            _s = 1312
        elseif _s == 409 then
            _s = 929
        elseif _s == 892 then
            D1[15] = J
            D1[16] = not _U.u_D111
            D1[13] = D1[16]
            if D1[16] then _s = 67 else _s = 1197 end
        elseif _s == 67 then
            D1[17] = J
            D1[16] = D1[12]
            if D1[12] then _s = 1314 else _s = 313 end
        elseif _s == 1197 then
            J = D1[15]
            if D1[13] then _s = 392 else _s = 1409 end
        elseif _s == 1314 then
            D1[16] = ((os[_U.fn47(_U.fn36(8826))]()-D1[14])<30)
            _s = 313
        elseif _s == 313 then
            D1[13] = D1[16]
            _s = 1197
        elseif _s == 392 then
            D1[18] = {D1[12]:GetChildren()}
            D1[19] = {ipairs(table.unpack(D1[18]))}
            D1[15] = D1[19][1]
            D1[17] = D1[19][3]
            D1[16] = D1[19][2]
            _s = 1278
        elseif _s == 1409 then
            D1[10] = A()
            _U.fn155 = _F.fn_155
            D1[12] = A()
            _U.fn154 = _F.fn_154
            D1[13] = A()
            _U.fn156 = _F.fn_156
            D1[14] = A()
            _U.fn157 = _F.invokePcall
            D1[15] = _F.fn_158
            D1[16] = L1:WaitForChild(_U.fn47(_U.fn36(8513)),30)
            D1[17] = L1:WaitForChild(_U.fn47(_U.fn36(8430)),30)
            D1[20] = J
            D1[18] = D1[16]
            if D1[16] then _s = 1009 else _s = 140 end
        elseif _s == 1278 then
            D1[15](D1[16],D1[17])
            if D1[17] then _s = 1010 else _s = 63 end
        elseif _s == 1009 then
            D1[18] = D1[16]:FindFirstChild(_U.fn47(_U.fn36(8439)))
            _s = 140
        elseif _s == 140 then
            J = D1[20]
            D1[23] = D1[18]
            D1[24] = J
            D1[21] = J
            if D1[18] then _s = 290 else _s = 457 end
        elseif _s == 1010 then
            D1[22] = _U.fn47
            D1[24] = _U.fn36
            D1[20] = J
            D1[22] = D1[18][D1[22](D1[24](8296))]:find(_U.fn47(_U.fn36(8365)),1,true)
            D1[19] = D1[22]
            if D1[22] then _s = 1086 else _s = 662 end
        elseif _s == 63 then
            if not _U.u_D111 then _s = 1121 else _s = 1378 end
        elseif _s == 290 then
            D1[23] = D1[18]:FindFirstChild(_U.fn47(_U.fn36(8319)))
            _s = 457
        elseif _s == 457 then
            D1[22] = D1[15](D1[23])
            D1[20] = D1[22]
            if D1[22] then _s = 234 else _s = 446 end
        elseif _s == 1086 then
            D1[19] = D1[18]:FindFirstChild(_U.fn47(_U.fn36(8462)))
            _s = 662
        elseif _s == 662 then
            J = D1[20]
            if D1[19] then _s = 1085 else _s = 1713 end
        elseif _s == 1121 then
            task[_U.fn47(_U.fn36(8841))]((-446006+446006.5))
            _s = 1378
        elseif _s == 1378 then
            _s = 892
        elseif _s == 234 then
            J = D1[21]
            D1[22] = D1[18]
            D1[21] = A()
            D1[23] = J
            _U.u_D121 = D1[20]
            if D1[18] then _s = 77 else _s = 635 end
        elseif _s == 446 then
            D1[20] = {}
            _s = 234
        elseif _s == 1085 then
            _U.u_D111 = D1[18][_U.fn47(_U.fn36(8462))]
            _s = 63
        elseif _s == 1713 then
            _s = 1278
        elseif _s == 77 then
            D1[22] = D1[18]:FindFirstChild(_U.fn47(_U.fn36(8336)))
            _s = 635
        elseif _s == 635 then
            D1[24] = D1[23]
            D1[23] = D1[17]
            D1[20] = D1[15](D1[22])
            D1[22] = A()
            _U.u_D122 = D1[20]
            if D1[17] then _s = 1594 else _s = 590 end
        elseif _s == 1594 then
            D1[23] = D1[17]:FindFirstChild(_U.fn47(_U.fn36(8209)))
            _s = 590
        elseif _s == 590 then
            J = D1[24]
            D1[24] = D1[17]
            D1[20] = D1[15](D1[23])
            D1[23] = A()
            _U.u_D123 = D1[20]
            D1[25] = J
            if D1[17] then _s = 1456 else _s = 1761 end
        elseif _s == 1456 then
            D1[24] = D1[17]:FindFirstChild(_U.fn47(_U.fn36(8679)))
            _s = 1761
        elseif _s == 1761 then
            J = D1[25]
            D1[20] = D1[15](D1[24])
            D1[24] = A()
            D1[26] = J
            _U.u_D124 = D1[20]
            D1[25] = D1[18]
            if D1[18] then _s = 1445 else _s = 209 end
        elseif _s == 1445 then
            D1[25] = D1[18]:FindFirstChild(_U.fn47(_U.fn36(8423)))
            _s = 209
        elseif _s == 209 then
            J = D1[26]
            D1[20] = D1[15](D1[25])
            D1[25] = A()
            D1[26] = _F.fn_7
            _U.u_D125 = D1[20]
            D1[20] = A()
            D1[28] = _F.fn_8
            _U.u_D120 = D1[26]
            D1[27] = _F.fn_9
            D1[26] = A()
            _U.u_D126 = D1[27]
            D1[27] = A()
            _U.u_D127 = D1[28]
            D1[29] = _F.fn_10
            D1[28] = A()
            _U.u_D128 = D1[29]
            D1[30] = _U.fn47
            D1[32] = _U.fn36
            D1[38] = -67089+242948
            D1[37] = D1[38]+-2274
            D1[35] = 426878+D1[37]
            D1[34] = D1[35]-592008
            D1[33] = {D1[32](D1[34])}
            D1[31] = D1[30](table.unpack(D1[33]))
            D1[32] = _U.fn47
            D1[34] = _U.fn36
            D1[38] = 511983479%6637818
            D1[36] = -863164+D1[38]
            D1[35] = {D1[34](D1[36])}
            D1[33] = D1[32](table.unpack(D1[35]))
            D1[34] = _U.fn47
            D1[36] = _U.fn36
            D1[38] = -650204- -658667
            D1[37] = {D1[36](D1[38])}
            D1[35] = D1[34](table.unpack(D1[37]))
            D1[34] = -959887- -959932
            D1[36] = _U.fn47
            D1[38] = _U.fn36
            D1[41] = 252990455724%1698028759
            D1[40] = D1[41]%7188850
            D1[39] = {D1[38](D1[40])}
            D1[37] = D1[36](table.unpack(D1[39]))
            D1[38] = _U.fn47
            D1[40] = _U.fn36
            D1[42] = -644691+653060
            D1[41] = {D1[40](D1[42])}
            D1[39] = D1[38](table.unpack(D1[41]))
            D1[40] = _U.fn47
            D1[42] = _U.fn36
            D1[44] = 2807599686%11846377
            D1[43] = {D1[42](D1[44])}
            D1[41] = D1[40](table.unpack(D1[43]))
            D1[42] = _U.fn47
            D1[44] = _U.fn36
            D1[46] = -586938- -595343
            D1[45] = {D1[44](D1[46])}
            D1[43] = D1[42](table.unpack(D1[45]))
            D1[42] = _U.fn47
            D1[45] = _U.fn36
            D1[55] = -91520-621924
            D1[54] = D1[55]+3115535537
            D1[52] = 529506308442%D1[54]
            D1[50] = 49858+D1[52]
            D1[49] = D1[50]%19710963
            D1[47] = 1326669650%D1[49]
            D1[46] = {D1[45](D1[47])}
            D1[44] = D1[42](table.unpack(D1[46]))
            D1[42] = _U.fn47
            D1[46] = _U.fn36
            D1[50] = 15475087- -209112
            D1[48] = 1254744340%D1[50]
            D1[47] = {D1[46](D1[48])}
            D1[45] = D1[42](table.unpack(D1[47]))
            D1[46] = _U.fn47
            D1[48] = _U.fn36
            D1[51] = 75395497104%531008857
            D1[50] = D1[51]%8577704
            D1[49] = {D1[48](D1[50])}
            D1[47] = D1[46](table.unpack(D1[49]))
            D1[48] = _U.fn47
            D1[50] = _U.fn36
            D1[52] = 1033411254%15657615
            D1[51] = {D1[50](D1[52])}
            D1[49] = D1[48](table.unpack(D1[51]))
            D1[50] = _U.fn47
            D1[52] = _U.fn36
            D1[55] = 244821-446042
            D1[54] = D1[55]+209755
            D1[53] = {D1[52](D1[54])}
            D1[51] = D1[50](table.unpack(D1[53]))
            D1[52] = _U.fn47
            D1[54] = _U.fn36
            D1[58] = 82482+-807724
            D1[56] = -716966-D1[58]
            D1[55] = {D1[54](D1[56])}
            D1[53] = D1[52](table.unpack(D1[55]))
            D1[52] = -550578+550578
            D1[54] = _U.fn47
            D1[56] = _U.fn36
            D1[59] = 1290436120- -860102
            D1[58] = D1[59]%9708928
            D1[57] = {D1[56](D1[58])}
            D1[55] = D1[54](table.unpack(D1[57]))
            D1[29] = {[D1[31]]=false,[D1[33]]=true;[D1[35]]=D1[34];[D1[37]]=true;[D1[39]]=true,[D1[41]]=true;[D1[43]]=D1[44],[D1[45]]=true;[D1[47]]=true,[D1[49]]=true,[D1[51]]=true,[D1[53]]=D1[52];[D1[55]]=true}
            D1[30] = A()
            _U.u_D130 = D1[29]
            D1[31] = _U.fn47
            D1[33] = _U.fn36
            D1[35] = 1190138276%5891730
            D1[34] = {D1[33](D1[35])}
            D1[32] = D1[31](table.unpack(D1[34]))
            D1[33] = 628095621- -70411
            D1[31] = D1[33]%9815094
            D1[33] = _U.fn47
            D1[35] = _U.fn36
            D1[37] = -278813- -287307
            D1[36] = {D1[35](D1[37])}
            D1[34] = D1[33](table.unpack(D1[36]))
            D1[33] = 983281+-983231
            D1[35] = _U.fn47
            D1[37] = _U.fn36
            D1[39] = -316980- -325279
            D1[38] = {D1[37](D1[39])}
            D1[36] = D1[35](table.unpack(D1[38]))
            D1[37] = _U.fn47
            D1[39] = _U.fn36
            D1[45] = 4986250563%20745506
            D1[43] = 836195503%D1[45]
            D1[42] = D1[43]+-904647
            D1[44] = 739503+169802
            D1[43] = D1[44]+-1146937
            D1[41] = D1[42]-D1[43]
            D1[40] = {D1[39](D1[41])}
            D1[38] = D1[37](table.unpack(D1[40]))
            D1[37] = 285548+-285488
            D1[39] = _U.fn47
            D1[41] = _U.fn36
            D1[45] = -1945209- -911716
            D1[43] = -1024987-D1[45]
            D1[42] = {D1[41](D1[43])}
            D1[40] = D1[39](table.unpack(D1[42]))
            D1[41] = _U.fn47
            D1[43] = _U.fn36
            D1[46] = 3372851- -801120
            D1[45] = D1[46]%23802
            D1[44] = {D1[43](D1[45])}
            D1[42] = D1[41](table.unpack(D1[44]))
            D1[43] = _U.fn47
            D1[45] = _U.fn36
            D1[47] = -1034793- -1043594
            D1[46] = {D1[45](D1[47])}
            D1[44] = D1[43](table.unpack(D1[46]))
            D1[45] = _U.fn47
            D1[47] = _U.fn36
            D1[50] = -994081+207786512
            D1[51] = 396155914%22724062
            D1[49] = D1[50]%D1[51]
            D1[48] = {D1[47](D1[49])}
            D1[46] = D1[45](table.unpack(D1[48]))
            D1[47] = _U.fn47
            D1[49] = _U.fn36
            D1[51] = 638078+-629338
            D1[50] = {D1[49](D1[51])}
            D1[48] = D1[47](table.unpack(D1[50]))
            D1[47] = -855770- -855840
            D1[49] = _U.fn47
            D1[51] = _U.fn36
            D1[54] = -566483- -172002
            D1[53] = D1[54]+403318
            D1[52] = {D1[51](D1[53])}
            D1[50] = D1[49](table.unpack(D1[52]))
            D1[51] = _U.fn47
            D1[53] = _U.fn36
            D1[55] = 162970-154683
            D1[54] = {D1[53](D1[55])}
            D1[52] = D1[51](table.unpack(D1[54]))
            D1[53] = _U.fn47
            D1[55] = _U.fn36
            D1[57] = -749277- -757792
            D1[56] = {D1[55](D1[57])}
            D1[54] = D1[53](table.unpack(D1[56]))
            D1[55] = _U.fn47
            D1[57] = _U.fn36
            D1[59] = 1820522282%16550126
            D1[58] = {D1[57](D1[59])}
            D1[56] = D1[55](table.unpack(D1[58]))
            D1[57] = _U.fn47
            D1[59] = _U.fn36
            D1[68] = -658489+156590736
            D1[66] = 14644003191%D1[68]
            D1[64] = 6962579389%D1[66]
            D1[63] = D1[64]%6533999
            D1[61] = 190645101%D1[63]
            D1[60] = {D1[59](D1[61])}
            D1[58] = D1[57](table.unpack(D1[60]))
            D1[57] = _U.fn47
            D1[60] = _U.fn36
            D1[62] = -566079+574915
            D1[61] = {D1[60](D1[62])}
            D1[59] = D1[57](table.unpack(D1[61]))
            D1[57] = _U.fn47
            D1[61] = _U.fn36
            D1[63] = 2197746008%8652511
            D1[62] = {D1[61](D1[63])}
            D1[60] = D1[57](table.unpack(D1[62]))
            D1[62] = 522123-500235
            D1[61] = D1[62]+87119
            D1[57] = D1[61]+-109004
            D1[29] = {[D1[32]]=D1[31],[D1[34]]=D1[33];[D1[36]]=false,[D1[38]]=D1[37];[D1[40]]=false;[D1[42]]=false,[D1[44]]=false;[D1[46]]=false,[D1[48]]=D1[47],[D1[50]]=false;[D1[52]]=nil,[D1[54]]=false;[D1[56]]=false,[D1[58]]=D1[59],[D1[60]]=D1[57]}
            D1[32] = A()
            D1[31] = A()
            D1[33] = _F.fn_11
            _U.u_D131 = D1[29]
            D1[29] = {}
            _U.u_D132 = D1[29]
            D1[29] = A()
            _U.u_D129 = D1[33]
            D1[34] = _U.fn47
            D1[36] = _U.fn36
            D1[38] = -492176- -500648
            D1[37] = {D1[36](D1[38])}
            D1[35] = D1[34](table.unpack(D1[37]))
            D1[34] = _U.fn47
            D1[37] = _U.fn36
            D1[41] = -320943-85004
            D1[39] = -397188-D1[41]
            D1[38] = {D1[37](D1[39])}
            D1[36] = D1[34](table.unpack(D1[38]))
            D1[34] = _U.fn47
            D1[38] = _U.fn36
            D1[40] = 272701692%14352268
            D1[39] = {D1[38](D1[40])}
            D1[37] = D1[34](table.unpack(D1[39]))
            D1[34] = _U.fn47
            D1[39] = _U.fn36
            D1[41] = 160374-151979
            D1[40] = {D1[39](D1[41])}
            D1[38] = D1[34](table.unpack(D1[40]))
            D1[34] = _U.fn47
            D1[40] = _U.fn36
            D1[43] = -1007955+2032748
            D1[42] = D1[43]-1016408
            D1[41] = {D1[40](D1[42])}
            D1[39] = D1[34](table.unpack(D1[41]))
            D1[34] = 2065687712%11736862
            D1[40] = _U.fn47
            D1[42] = _U.fn36
            D1[44] = 56642468%7079282
            D1[43] = {D1[42](D1[44])}
            D1[41] = D1[40](table.unpack(D1[43]))
            D1[40] = -166051+166051
            D1[42] = _U.fn47
            D1[44] = _U.fn36
            D1[46] = -447203+455555
            D1[45] = {D1[44](D1[46])}
            D1[43] = D1[42](table.unpack(D1[45]))
            D1[44] = -71721- -819772
            D1[45] = 164140-912191
            D1[42] = D1[44]+D1[45]
            D1[44] = _U.fn47
            D1[46] = _U.fn36
            D1[48] = -764576- -773428
            D1[47] = {D1[46](D1[48])}
            D1[45] = D1[44](table.unpack(D1[47]))
            D1[44] = 611333+-611333
            D1[46] = _U.fn47
            D1[48] = _U.fn36
            D1[50] = 643460-634641
            D1[49] = {D1[48](D1[50])}
            D1[47] = D1[46](table.unpack(D1[49]))
            D1[46] = 5849938%172057
            D1[48] = _U.fn47
            D1[50] = _U.fn36
            D1[62] = 683613949-224985
            D1[60] = 130526277533%D1[62]
            D1[61] = 898198+7953420
            D1[59] = D1[60]%D1[61]
            D1[57] = 589676-D1[59]
            D1[55] = -203101+D1[57]
            D1[54] = D1[55]+-209993
            D1[52] = -614942-D1[54]
            D1[51] = {D1[50](D1[52])}
            D1[49] = D1[48](table.unpack(D1[51]))
            D1[48] = 767497275%9475275
            D1[50] = _U.fn47
            D1[52] = _U.fn36
            D1[56] = -422500+9009475
            D1[54] = 1236532972%D1[56]
            D1[53] = {D1[52](D1[54])}
            D1[51] = D1[50](table.unpack(D1[53]))
            D1[55] = 194570- -189625
            D1[54] = D1[55]- -592593
            D1[53] = D1[54]+-1491319
            D1[52] = D1[53]-64910
            D1[50] = D1[52]+579441
            D1[52] = _U.fn47
            D1[54] = _U.fn36
            D1[56] = 1012509358%14464294
            D1[55] = {D1[54](D1[56])}
            D1[53] = D1[52](table.unpack(D1[55]))
            D1[52] = -411016+411016
            D1[54] = _U.fn47
            D1[56] = _U.fn36
            D1[60] = 958076-831616
            D1[58] = -117582+D1[60]
            D1[57] = {D1[56](D1[58])}
            D1[55] = D1[54](table.unpack(D1[57]))
            D1[54] = -284437+284437
            D1[56] = _U.fn47
            D1[58] = _U.fn36
            D1[63] = -1233961- -841810
            D1[62] = D1[63]- -758303
            D1[61] = D1[62]+118693963
            D1[60] = D1[61]%10822898
            D1[59] = {D1[58](D1[60])}
            D1[57] = D1[56](table.unpack(D1[59]))
            D1[61] = 451107969521%2108043068
            D1[59] = -238838+D1[61]
            D1[62] = 302779318-899811
            D1[60] = -847736+D1[62]
            D1[58] = D1[59]%D1[60]
            D1[65] = -296383+-538267
            D1[63] = 581933+D1[65]
            D1[61] = 8313738-D1[63]
            D1[59] = 171926+D1[61]
            D1[56] = D1[58]%D1[59]
            D1[58] = _U.fn47
            D1[60] = _U.fn36
            D1[63] = -116107+-876185
            D1[62] = D1[63]- -1000782
            D1[61] = {D1[60](D1[62])}
            D1[59] = D1[58](table.unpack(D1[61]))
            D1[61] = 1679612-788520
            D1[58] = 891092-D1[61]
            D1[60] = _U.fn47
            D1[62] = _U.fn36
            D1[67] = 1028892-249843
            D1[68] = -234691- -117019
            D1[66] = D1[67]+D1[68]
            D1[65] = D1[66]-531506
            D1[64] = D1[65]+-121548
            D1[63] = {D1[62](D1[64])}
            D1[61] = D1[60](table.unpack(D1[63]))
            D1[62] = 342641+105003
            D1[69] = 203685340051%1055424221
            D1[70] = -580555+11018579
            D1[68] = D1[69]%D1[70]
            D1[66] = -1621+D1[68]
            D1[65] = D1[66]+1547355375
            D1[64] = D1[65]%8274973
            D1[63] = D1[64]+426622
            D1[60] = D1[62]-D1[63]
            D1[62] = _U.fn47
            D1[64] = _U.fn36
            D1[66] = 647748234%9387530
            D1[65] = {D1[64](D1[66])}
            D1[63] = D1[62](table.unpack(D1[65]))
            D1[65] = 2828285-844603
            D1[62] = 124971966%D1[65]
            D1[64] = _U.fn47
            D1[66] = _U.fn36
            D1[68] = 2616993641%11088920
            D1[67] = {D1[66](D1[68])}
            D1[65] = D1[64](table.unpack(D1[67]))
            D1[64] = -297936- -297936
            D1[66] = _U.fn47
            D1[68] = _U.fn36
            D1[72] = -136581- -947239
            D1[70] = 145926821%D1[72]
            D1[69] = {D1[68](D1[70])}
            D1[67] = D1[66](table.unpack(D1[69]))
            D1[68] = _U.fn47
            D1[70] = _U.fn36
            D1[72] = -1007538- -1016326
            D1[71] = {D1[70](D1[72])}
            D1[69] = D1[68](table.unpack(D1[71]))
            D1[70] = _U.fn47
            D1[72] = _U.fn36
            D1[74] = 906448+-897725
            D1[73] = {D1[72](D1[74])}
            D1[71] = D1[70](table.unpack(D1[73]))
            D1[72] = _U.fn47
            D1[74] = _U.fn36
            D1[76] = -89876+98456
            D1[75] = {D1[74](D1[76])}
            D1[73] = D1[72](table.unpack(D1[75]))
            D1[82] = -403554+268469
            D1[80] = -857579-D1[82]
            D1[79] = D1[80]+1943124210
            D1[78] = D1[79]-270631
            D1[76] = -567855+D1[78]
            D1[75] = D1[76]%27965872
            D1[72] = 2276349842%D1[75]
            D1[74] = _U.fn47
            D1[76] = _U.fn36
            D1[79] = 1270866043%5935544
            D1[78] = D1[79]+-650767
            D1[77] = {D1[76](D1[78])}
            D1[75] = D1[74](table.unpack(D1[77]))
            D1[74] = 3078055512%12987576
            D1[33] = {[D1[35]]=D1[36],[D1[37]]=D1[38],[D1[39]]=D1[34];[D1[41]]=D1[40];[D1[43]]=D1[42];[D1[45]]=D1[44];[D1[47]]=D1[46],[D1[49]]=D1[48],[D1[51]]=D1[50],[D1[53]]=D1[52];[D1[55]]=D1[54];[D1[57]]=D1[56],[D1[59]]=D1[58],[D1[61]]=D1[60];[D1[63]]=D1[62];[D1[65]]=D1[64],[D1[67]]=nil;[D1[69]]=nil,[D1[71]]=nil,[D1[73]]=D1[72];[D1[75]]=D1[74]}
            D1[34] = A()
            D1[35] = _F.fn_12
            _U.u_D134 = D1[33]
            D1[36] = A()
            D1[33] = A()
            D1[37] = _F.fn_13
            _U.u_D133 = D1[35]
            D1[35] = {}
            _U.u_D136 = D1[35]
            D1[38] = _F.fn_14
            D1[35] = A()
            _U.u_D135 = D1[37]
            D1[37] = A()
            _U.u_D137 = D1[38]
            D1[38] = _F.fn_15
            D1[40] = _U.fn47
            D1[42] = _U.fn36
            D1[44] = 943354603%5717249
            D1[43] = {D1[42](D1[44])}
            D1[41] = D1[40](table.unpack(D1[43]))
            D1[42] = _U.fn47
            D1[44] = _U.fn36
            D1[53] = -620361- -248801
            D1[51] = 10035443-D1[53]
            D1[49] = 1447267065%D1[51]
            D1[47] = 1636608-D1[49]
            D1[46] = D1[47]+-934733
            D1[45] = {D1[44](D1[46])}
            D1[43] = D1[42](table.unpack(D1[45]))
            D1[44] = _U.fn47
            D1[46] = _U.fn36
            D1[42] = {}
            D1[48] = 2883013979%13663534
            D1[47] = {D1[46](D1[48])}
            D1[45] = D1[44](table.unpack(D1[47]))
            D1[44] = -714004+-999285996
            D1[39] = {[D1[41]]=nil,[D1[43]]=D1[42],[D1[45]]=D1[44]}
            D1[40] = A()
            _U.u_D140 = D1[39]
            D1[39] = A()
            D1[41] = _F.fn_16
            _U.u_D139 = D1[41]
            D1[42] = _F.fn_17
            D1[41] = A()
            D1[43] = _F.fn_18
            D1[44] = J
            _U.u_D141 = D1[42]
            D1[42] = A()
            D1[46] = J
            _U.u_D142 = D1[43]
            D1[47] = _U.u_D123
            D1[45] = D1[47]
            if D1[47] then _s = 1157 else _s = 614 end
        elseif _s == 1157 then
            D1[48] = J
            D1[49] = _U.u_D123[_U.fn47(_U.fn36(8435))]
            D1[47] = D1[49]
            if D1[49] then _s = 69 else _s = 877 end
        elseif _s == 614 then
            J = D1[46]
            D1[44] = A()
            _U.u_D144 = D1[45]or 0.016666666666667
            D1[46] = _U.fn47
            D1[49] = {_U.fn36(8667)}
            D1[50] = J
            D1[48] = J
            D1[43] = math[D1[46](table.unpack(D1[49]))]
            D1[51] = _U.u_D123
            D1[49] = D1[51]
            if D1[51] then _s = 1645 else _s = 1564 end
        elseif _s == 69 then
            D1[47] = tonumber(_U.u_D123[_U.fn47(_U.fn36(8435))][_U.fn47(_U.fn36(8222))])
            _s = 877
        elseif _s == 877 then
            D1[45] = D1[47]
            _s = 614
        elseif _s == 1645 then
            D1[52] = J
            D1[53] = _U.u_D123[_U.fn47(_U.fn36(8435))]
            D1[51] = D1[53]
            if D1[53] then _s = 1609 else _s = 1339 end
        elseif _s == 1564 then
            D1[47] = D1[49]
            if D1[49] then _s = 1385 else _s = 1005 end
        elseif _s == 1609 then
            D1[51] = tonumber(_U.u_D123[_U.fn47(_U.fn36(8435))][_U.fn47(_U.fn36(8832))])
            _s = 1339
        elseif _s == 1339 then
            D1[49] = D1[51]
            _s = 1564
        elseif _s == 1385 then
            J = D1[48]
            D1[48] = _U.u_D144
            D1[46] = D1[47]/D1[48]
            D1[45] = D1[43](D1[46])
            D1[43] = A()
            _U.u_D143 = D1[45]
            D1[45] = 500786401%8487888
            D1[46] = A()
            _U.u_D146 = D1[45]
            D1[48] = _U.fn47
            D1[50] = _U.fn36
            D1[56] = 6603-90090
            D1[54] = -28158+D1[56]
            D1[52] = -103046-D1[54]
            D1[51] = {D1[50](D1[52])}
            D1[49] = D1[48](table.unpack(D1[51]))
            D1[45] = Random[D1[49]]
            D1[47] = D1[45]()
            D1[45] = A()
            _U.u_D145 = D1[47]
            D1[47] = A()
            D1[48] = _F.fn_51
            D1[49] = _F.fn_52
            _U.u_D147 = D1[48]
            D1[48] = A()
            D1[50] = _F.fn_53
            _U.u_D148 = D1[49]
            D1[49] = A()
            _U.u_D149 = D1[50]
            D1[52] = _U.fn47
            D1[54] = _U.fn36
            D1[57] = 1034806-487415
            D1[56] = D1[57]-538565
            D1[55] = {D1[54](D1[56])}
            D1[53] = D1[52](table.unpack(D1[55]))
            D1[50] = os[D1[53]]
            D1[51] = D1[50]()
            D1[50] = A()
            D1[52] = _F.fn_54
            _U.u_D150 = D1[51]
            D1[53] = _F.fn_55
            D1[51] = A()
            _U.u_D151 = D1[52]
            D1[52] = A()
            D1[54] = _F.fn_56
            _U.u_D152 = D1[53]
            D1[55] = _F.fn_57
            D1[53] = A()
            _U.u_D153 = D1[54]
            D1[54] = A()
            D1[56] = _F.fn_58
            _U.u_D154 = D1[55]
            D1[55] = A()
            _U.u_D155 = D1[56]
            D1[57] = _F.fn_59
            D1[56] = A()
            _U.u_D156 = D1[57]
            D1[58] = _U.u_D17
            D1[59] = _U.fn47
            D1[61] = _U.fn36
            D1[67] = 697495+611945
            D1[65] = -516134+D1[67]
            D1[63] = 802037-D1[65]
            D1[62] = {D1[61](D1[63])}
            D1[60] = D1[59](table.unpack(D1[62]))
            D1[57] = D1[58][D1[60]]
            D1[59] = _F.fn_60
            D1[58] = A()
            _U.fn70C = D1[57]
            D1[60] = _F.fn_61
            D1[57] = A()
            _U.u_D157 = D1[59]
            D1[59] = A()
            D1[61] = _F.fn_62
            _U.u_D159 = D1[60]
            D1[62] = _F.fn_63
            D1[60] = A()
            _U.u_D160 = D1[61]
            D1[61] = A()
            _U.u_D161 = D1[62]
            D1[65] = A()
            _U.u_D165 = nil
            D1[62] = A()
            _U.u_D162 = nil
            D1[63] = A()
            _U.u_D163 = nil
            D1[64] = A()
            D1[66] = _F.fn_64
            _U.u_D164 = D1[66]
            D1[66] = _F.fn_65
            D1[69] = _U.fn47
            D1[67] = _F.fn_66
            D1[71] = _U.fn36
            D1[73] = 553219-544761
            D1[72] = {D1[71](D1[73])}
            D1[70] = D1[69](table.unpack(D1[72]))
            D1[71] = _U.fn47
            D1[73] = _U.fn36
            D1[75] = -689901+698117
            D1[74] = {D1[73](D1[75])}
            D1[72] = D1[71](table.unpack(D1[74]))
            D1[71] = 394889+-394873
            D1[73] = _U.fn47
            D1[75] = _U.fn36
            D1[80] = 103126+30677
            D1[78] = 487131+D1[80]
            D1[77] = D1[78]-612482
            D1[76] = {D1[75](D1[77])}
            D1[74] = D1[73](table.unpack(D1[76]))
            D1[73] = 479748-479746
            D1[75] = _U.fn47
            D1[77] = _U.fn36
            D1[81] = 470933536%5123135
            D1[79] = 926745675%D1[81]
            D1[78] = {D1[77](D1[79])}
            D1[76] = D1[75](table.unpack(D1[78]))
            D1[75] = 446104681%2655385
            D1[69] = {[D1[72]]=D1[71],[D1[74]]=D1[73];[D1[76]]=D1[75]}
            D1[71] = _U.fn47
            D1[73] = _U.fn36
            D1[79] = 685125876313%2796488458
            D1[78] = D1[79]%14053832
            D1[76] = -833293-D1[78]
            D1[84] = 3484287780%23439472
            D1[82] = 652976512%D1[84]
            D1[80] = 317216928%D1[82]
            D1[78] = -191650+D1[80]
            D1[77] = D1[78]- -42650
            D1[75] = D1[76]+D1[77]
            D1[74] = {D1[73](D1[75])}
            D1[72] = D1[71](table.unpack(D1[74]))
            D1[73] = _U.fn47
            D1[75] = _U.fn36
            D1[77] = -396824+405040
            D1[76] = {D1[75](D1[77])}
            D1[74] = D1[73](table.unpack(D1[76]))
            D1[73] = 3233317000%16247824
            D1[75] = _U.fn47
            D1[77] = _U.fn36
            D1[79] = 844751-836299
            D1[78] = {D1[77](D1[79])}
            D1[76] = D1[75](table.unpack(D1[78]))
            D1[75] = -134022- -134025
            D1[77] = _U.fn47
            D1[79] = _U.fn36
            D1[81] = 2908844500%14471821
            D1[80] = {D1[79](D1[81])}
            D1[78] = D1[77](table.unpack(D1[80]))
            D1[77] = 104296-104294
            D1[71] = {[D1[74]]=D1[73];[D1[76]]=D1[75];[D1[78]]=D1[77]}
            D1[73] = _U.fn47
            D1[75] = _U.fn36
            D1[77] = 1344014118%12444499
            D1[76] = {D1[75](D1[77])}
            D1[74] = D1[73](table.unpack(D1[76]))
            D1[75] = _U.fn47
            D1[77] = _U.fn36
            D1[79] = 428114+-419898
            D1[78] = {D1[77](D1[79])}
            D1[76] = D1[75](table.unpack(D1[78]))
            D1[77] = 1459041-455843
            D1[75] = D1[77]+-1003162
            D1[77] = _U.fn47
            D1[79] = _U.fn36
            D1[81] = -712090+720542
            D1[80] = {D1[79](D1[81])}
            D1[78] = D1[77](table.unpack(D1[80]))
            D1[77] = 342535-342531
            D1[79] = _U.fn47
            D1[81] = _U.fn36
            D1[83] = -430345+438824
            D1[82] = {D1[81](D1[83])}
            D1[80] = D1[79](table.unpack(D1[82]))
            D1[81] = -748690- -947928
            D1[79] = D1[81]+-199235
            D1[73] = {[D1[76]]=D1[75];[D1[78]]=D1[77];[D1[80]]=D1[79]}
            D1[68] = {[D1[70]]=D1[69];[D1[72]]=D1[71],[D1[74]]=D1[73]}
            D1[69] = A()
            _U.u_D169 = D1[68]
            D1[68] = -710710+710712.5
            D1[70] = A()
            _U.u_D170 = D1[68]
            D1[74] = _U.fn47
            D1[72] = {}
            D1[76] = _U.fn36
            D1[78] = 608247142%6834141
            D1[77] = {D1[76](D1[78])}
            D1[75] = D1[74](table.unpack(D1[77]))
            D1[74] = _U.fn47
            D1[77] = _U.fn36
            D1[79] = -365553+374080
            D1[78] = {D1[77](D1[79])}
            D1[76] = D1[74](table.unpack(D1[78]))
            D1[73] = {[D1[75]]=D1[76]}
            D1[71] = setmetatable(D1[72],D1[73])
            D1[68] = A()
            _U.u_D168 = D1[71]
            D1[71] = A()
            D1[72] = _F.fn_67
            _U.u_D171 = D1[72]
            D1[74] = _F.fn_68
            D1[72] = A()
            D1[73] = _F.fn_69
            _U.u_D172 = D1[73]
            D1[73] = A()
            _U.u_D173 = D1[74]
            D1[75] = A()
            D1[74] = _F.fn_70
            _U.u_D165 = D1[74]
            D1[76] = _F.fn_71
            _U.u_D175 = D1[76]
            D1[76] = _F.fn_72
            D1[78] = _F.fn_73
            D1[77] = A()
            _U.u_D162 = D1[76]
            _U.u_D177 = D1[78]
            D1[78] = _F.fn_74
            _U.u_D163 = D1[78]
            D1[80] = _U.fn47
            D1[82] = _U.fn36
            D1[88] = 36054370%1194152
            D1[86] = -660084+D1[88]
            D1[84] = 438536+D1[86]
            D1[83] = {D1[82](D1[84])}
            D1[81] = D1[80](table.unpack(D1[83]))
            D1[79] = D1[38](D1[81],D1[66])
            D1[80] = _U.fn47
            D1[82] = _U.fn36
            D1[85] = -344300+-33803
            D1[84] = D1[85]- -386813
            D1[83] = {D1[82](D1[84])}
            D1[81] = D1[80](table.unpack(D1[83]))
            D1[79] = D1[38](D1[81],D1[67])
            D1[80] = _U.fn47
            D1[82] = _U.fn36
            D1[87] = 2672205848-916273
            D1[86] = D1[87]%12139906
            D1[84] = 17867631%D1[86]
            D1[83] = {D1[82](D1[84])}
            D1[81] = D1[80](table.unpack(D1[83]))
            D1[80] = _F.fn_75
            D1[79] = D1[38](D1[81],D1[80])
            D1[80] = _U.fn47
            D1[82] = _U.fn36
            D1[84] = 516131576%15180093
            D1[83] = {D1[82](D1[84])}
            D1[81] = D1[80](table.unpack(D1[83]))
            D1[80] = _F.fn_76
            D1[79] = D1[38](D1[81],D1[80])
            D1[80] = _U.fn47
            D1[82] = _U.fn36
            D1[90] = 33989727- -187661
            D1[88] = 6935159520%D1[90]
            D1[86] = 1643992592%D1[88]
            D1[84] = 2022457789%D1[86]
            D1[83] = {D1[82](D1[84])}
            D1[81] = {D1[80](table.unpack(D1[83]))}
            D1[79] = D1[38](table.unpack(D1[81]))
            D1[80] = _U.fn47
            D1[82] = _U.fn36
            D1[84] = 2685194945%16473536
            D1[83] = {D1[82](D1[84])}
            D1[81] = {D1[80](table.unpack(D1[83]))}
            D1[79] = D1[38](table.unpack(D1[81]))
            D1[80] = _U.fn47
            D1[82] = _U.fn36
            D1[84] = -572688+581010
            D1[83] = {D1[82](D1[84])}
            D1[81] = {D1[80](table.unpack(D1[83]))}
            D1[79] = D1[38](table.unpack(D1[81]))
            D1[80] = _U.fn47
            D1[82] = _U.fn36
            D1[84] = 8084734%897372
            D1[83] = {D1[82](D1[84])}
            D1[81] = {D1[80](table.unpack(D1[83]))}
            D1[79] = D1[38](table.unpack(D1[81]))
            D1[80] = _U.fn47
            D1[82] = _U.fn36
            D1[87] = 289800+-583351
            D1[92] = 809654+-692788
            D1[90] = -89792-D1[92]
            D1[88] = -563966+D1[90]
            D1[86] = D1[87]-D1[88]
            D1[84] = 485848-D1[86]
            D1[83] = {D1[82](D1[84])}
            D1[81] = {D1[80](table.unpack(D1[83]))}
            D1[79] = D1[38](table.unpack(D1[81]))
            D1[80] = _U.fn47
            D1[82] = _U.fn36
            D1[84] = 588840-579969
            D1[83] = {D1[82](D1[84])}
            D1[81] = {D1[80](table.unpack(D1[83]))}
            D1[79] = D1[38](table.unpack(D1[81]))
            D1[80] = _U.fn47
            D1[82] = _U.fn36
            D1[84] = -251007+259562
            D1[83] = {D1[82](D1[84])}
            D1[81] = {D1[80](table.unpack(D1[83]))}
            D1[79] = D1[38](table.unpack(D1[81]))
            D1[80] = _U.fn47
            D1[82] = _U.fn36
            D1[86] = -540976+532450
            D1[84] = 17221+D1[86]
            D1[83] = {D1[82](D1[84])}
            D1[81] = D1[80](table.unpack(D1[83]))
            D1[80] = _F.fn_77
            D1[79] = D1[38](D1[81],D1[80])
            D1[80] = _U.fn47
            D1[82] = _U.fn36
            D1[84] = -426423- -434789
            D1[83] = {D1[82](D1[84])}
            D1[81] = D1[80](table.unpack(D1[83]))
            D1[80] = _F.fn_78
            D1[79] = D1[38](D1[81],D1[80])
            D1[79] = _F.fn_79
            D1[81] = _U.fn47
            D1[83] = _U.fn36
            D1[85] = -358560- -367404
            D1[84] = {D1[83](D1[85])}
            D1[82] = D1[81](table.unpack(D1[84]))
            D1[83] = _U.fn47
            D1[85] = _U.fn36
            D1[87] = -285671- -293962
            D1[86] = {D1[85](D1[87])}
            D1[84] = D1[83](table.unpack(D1[86]))
            D1[85] = _U.fn47
            D1[87] = _U.fn36
            D1[94] = -428864+-916846
            D1[93] = D1[94]- -921883
            D1[91] = -616701+D1[93]
            D1[89] = -1031746-D1[91]
            D1[88] = {D1[87](D1[89])}
            D1[86] = D1[85](table.unpack(D1[88]))
            D1[87] = _U.fn47
            D1[89] = _U.fn36
            D1[93] = 280669979%2220225
            D1[92] = D1[93]+-622111
            D1[91] = D1[92]-291119
            D1[90] = {D1[89](D1[91])}
            D1[88] = D1[87](table.unpack(D1[90]))
            D1[89] = _U.fn47
            D1[91] = _U.fn36
            D1[93] = 149318919%7110003
            D1[92] = {D1[91](D1[93])}
            D1[90] = D1[89](table.unpack(D1[92]))
            D1[80] = {[D1[82]]=true;[D1[84]]=true;[D1[86]]=true;[D1[88]]=true,[D1[90]]=true}
            D1[81] = A()
            _U.u_D181 = D1[80]
            D1[80] = A()
            D1[82] = _F.fn_80
            _U.u_D180 = D1[82]
            D1[82] = -228127+-999771873
            D1[85] = 110496717%2961659
            D1[83] = -999084666-D1[85]
            D1[84] = A()
            _U.u_D184 = D1[82]
            D1[82] = A()
            _U.u_D182 = D1[83]
            D1[87] = 2952677531%20470373
            D1[85] = 647640290%D1[87]
            D1[86] = _F.fn_81
            D1[83] = D1[79](D1[85],D1[86])
            D1[82] = N(D1[82])
            D1[84] = N(D1[84])
            D1[83] = 737183630%3685918
            D1[84] = _F.fn_82
            D1[82] = D1[79](D1[83],D1[84])
            D1[83] = A()
            D1[82] = {}
            _U.u_D183 = D1[82]
            D1[82] = -838384- -838384
            D1[84] = A()
            _U.u_D184 = D1[82]
            D1[85] = 787524+-787509
            D1[86] = _F.fn_83
            D1[84] = N(D1[84])
            D1[83] = N(D1[83])
            D1[82] = D1[79](D1[85],D1[86])
            D1[82] = _U.fn47
            D1[84] = _U.fn36
            D1[86] = 440591+-431876
            D1[85] = {D1[84](D1[86])}
            D1[83] = D1[82](table.unpack(D1[85]))
            D1[82] = A()
            _U.u_D182 = D1[83]
            D1[84] = -897476- -897479
            D1[85] = _F.fn_84
            D1[82] = N(D1[82])
            D1[83] = D1[79](D1[84],D1[85])
            D1[83] = _F.fn_85
            D1[82] = A()
            _U.u_D182 = D1[83]
            D1[84] = _F.fn_86
            D1[83] = A()
            D1[85] = _F.fn_87
            _U.u_D183 = D1[84]
            D1[84] = A()
            D1[88] = A()
            _U.u_D184 = D1[85]
            _U.u_D188 = nil
            D1[85] = A()
            _U.u_D185 = nil
            D1[86] = A()
            D1[89] = _F.fn_88
            D1[90] = _F.fn_89
            _U.u_D186 = nil
            D1[87] = A()
            D1[91] = A()
            _U.u_D187 = D1[89]
            D1[89] = A()
            _U.u_D189 = D1[90]
            _U.u_D191 = nil
            D1[93] = _F.fn_90
            D1[92] = _F.fn_91
            D1[90] = A()
            _U.u_D190 = D1[92]
            D1[92] = A()
            D1[94] = _F.fn_92
            _U.u_D192 = D1[93]
            D1[95] = _F.fn_93
            D1[93] = A()
            D1[96] = _F.fn_94
            _U.u_D193 = D1[94]
            D1[97] = _F.fn_95
            D1[94] = A()
            _U.u_D194 = D1[95]
            D1[95] = A()
            _U.u_D195 = D1[96]
            D1[96] = A()
            D1[98] = A()
            _U.u_D196 = D1[97]
            _U.u_D198 = nil
            D1[97] = _F.fn_96
            D1[100] = _F.fn_97
            D1[99] = A()
            _U.u_D199 = D1[100]
            D1[101] = A()
            _U.u_D1101 = nil
            D1[100] = _F.fn_98
            D1[103] = _F.fn_99
            D1[104] = A()
            D1[105] = _F.fn_100
            D1[102] = A()
            _U.u_D1102 = D1[103]
            _U.u_D1104 = nil
            D1[103] = A()
            D1[106] = _F.fn_101
            _U.u_D1103 = D1[105]
            D1[105] = A()
            _U.u_D1105 = D1[106]
            D1[106] = _U.u_D129
            D1[109] = _U.u_U1
            D1[110] = _U.fn47
            D1[112] = _U.fn36
            D1[114] = 261742+-252936
            D1[113] = {D1[112](D1[114])}
            D1[111] = D1[110](table.unpack(D1[113]))
            D1[110] = _F.fn_102
            D1[108] = D1[109][D1[111]]
            D1[111] = D1[108].Connect
            D1[109] = {D1[111](D1[108],D1[110])}
            D1[107] = D1[106](table.unpack(D1[109]))
            D1[106] = _U.u_D129
            D1[109] = _U.u_D14
            D1[110] = _U.fn47
            D1[112] = _U.fn36
            D1[116] = 790844+-1539382
            D1[114] = 756931+D1[116]
            D1[113] = {D1[112](D1[114])}
            D1[111] = D1[110](table.unpack(D1[113]))
            D1[110] = _F.antiAfk
            D1[108] = D1[109][D1[111]]
            D1[111] = D1[108].Connect
            D1[109] = {D1[111](D1[108],D1[110])}
            D1[107] = D1[106](table.unpack(D1[109]))
            D1[106] = _U.u_D129
            D1[109] = _U.u_D14
            D1[110] = _U.fn47
            D1[112] = _U.fn36
            D1[114] = -956974+965645
            D1[113] = {D1[112](D1[114])}
            D1[111] = D1[110](table.unpack(D1[113]))
            D1[108] = D1[109][D1[111]]
            D1[111] = D1[108].Connect
            D1[110] = _F.fn_104
            D1[109] = {D1[111](D1[108],D1[110])}
            D1[107] = D1[106](table.unpack(D1[109]))
            D1[106] = _U.u_E1
            D1[109] = _U.fn47
            D1[111] = _U.fn36
            D1[113] = 908227-899638
            D1[112] = {D1[111](D1[113])}
            D1[110] = D1[109](table.unpack(D1[112]))
            D1[109] = _U.fn47
            D1[112] = _U.fn36
            D1[114] = 3284417597%14794634
            D1[113] = {D1[112](D1[114])}
            D1[111] = D1[109](table.unpack(D1[113]))
            D1[109] = _U.fn47
            D1[113] = _U.fn36
            D1[115] = 809034-800564
            D1[114] = {D1[113](D1[115])}
            D1[112] = D1[109](table.unpack(D1[114]))
            D1[109] = _U.fn47
            D1[114] = _U.fn36
            D1[117] = 75920369233%3036940777
            D1[116] = D1[117]%14585492
            D1[115] = {D1[114](D1[116])}
            D1[113] = D1[109](table.unpack(D1[115]))
            D1[109] = _U.fn47
            D1[115] = _U.fn36
            D1[117] = 203933424%2549065
            D1[116] = {D1[115](D1[117])}
            D1[114] = D1[109](table.unpack(D1[116]))
            D1[109] = _U.fn47
            D1[116] = _U.fn36
            D1[118] = -700602+709214
            D1[117] = {D1[116](D1[118])}
            D1[115] = D1[109](table.unpack(D1[117]))
            D1[109] = _U.fn47
            D1[117] = _U.fn36
            D1[119] = 695526-687158
            D1[118] = {D1[117](D1[119])}
            D1[116] = D1[109](table.unpack(D1[118]))
            D1[109] = _U.fn47
            D1[118] = _U.fn36
            D1[120] = 481775-473462
            D1[119] = {D1[118](D1[120])}
            D1[117] = D1[109](table.unpack(D1[119]))
            D1[109] = _U.fn47
            D1[119] = _U.fn36
            D1[121] = 2915513716%11433354
            D1[120] = {D1[119](D1[121])}
            D1[118] = D1[109](table.unpack(D1[120]))
            D1[120] = _U.fn47
            D1[122] = _U.fn36
            D1[128] = 1896102847- -521149
            D1[127] = D1[128]-478878
            D1[126] = D1[127]%9737167
            D1[124] = 670672069%D1[126]
            D1[123] = {D1[122](D1[124])}
            D1[121] = D1[120](table.unpack(D1[123]))
            D1[109] = UDim2[D1[121]]
            D1[120] = 300570-299910
            D1[121] = 853205900%15800100
            D1[119] = D1[109](D1[120],D1[121])
            D1[109] = _U.fn47
            D1[121] = _U.fn36
            D1[123] = 1650393356%10063322
            D1[122] = {D1[121](D1[123])}
            D1[120] = D1[109](table.unpack(D1[122]))
            D1[109] = _U.fn47
            D1[122] = _U.fn36
            D1[124] = 594104-585386
            D1[123] = {D1[122](D1[124])}
            D1[121] = D1[109](table.unpack(D1[123]))
            D1[109] = _U.fn47
            D1[123] = _U.fn36
            D1[126] = 894077+-194291
            D1[127] = -593275+-97947
            D1[125] = D1[126]+D1[127]
            D1[124] = {D1[123](D1[125])}
            D1[122] = D1[109](table.unpack(D1[124]))
            D1[123] = _U.fn47
            D1[125] = _U.fn36
            D1[127] = 527085680%7320520
            D1[126] = {D1[125](D1[127])}
            D1[124] = D1[123](table.unpack(D1[126]))
            D1[125] = 130249475028%561475840
            D1[123] = D1[125]%8847674
            D1[125] = _U.fn47
            D1[127] = _U.fn36
            D1[129] = 674449+-665787
            D1[128] = {D1[127](D1[129])}
            D1[126] = D1[125](table.unpack(D1[128]))
            D1[127] = _U.fn47
            D1[129] = _U.fn36
            D1[131] = -764547+773415
            D1[130] = {D1[129](D1[131])}
            D1[128] = D1[127](table.unpack(D1[130]))
            D1[129] = _U.fn47
            D1[131] = _U.fn36
            D1[133] = 408665335%15717568
            D1[132] = {D1[131](D1[133])}
            D1[130] = D1[129](table.unpack(D1[132]))
            D1[133] = _U.fn47
            D1[135] = _U.fn36
            D1[137] = 972348188%12465891
            D1[136] = {D1[135](D1[137])}
            D1[134] = D1[133](table.unpack(D1[136]))
            D1[131] = Enum[D1[134]]
            D1[132] = _U.fn47
            D1[134] = _U.fn36
            D1[137] = 144674+13518149
            D1[136] = D1[137]%1365449
            D1[135] = {D1[134](D1[136])}
            D1[133] = D1[132](table.unpack(D1[135]))
            D1[129] = D1[131][D1[133]]
            D1[131] = _U.fn47
            D1[133] = _U.fn36
            D1[136] = 52049416203%1531103739
            D1[135] = D1[136]%11715263
            D1[134] = {D1[133](D1[135])}
            D1[132] = D1[131](table.unpack(D1[134]))
            D1[133] = _U.fn47
            D1[135] = _U.fn36
            D1[137] = 1288885304%11717060
            D1[136] = {D1[135](D1[137])}
            D1[134] = D1[133](table.unpack(D1[136]))
            D1[131] = {[D1[134]]=false}
            D1[108] = {[D1[110]]=D1[111],[D1[112]]=D1[113],[D1[114]]=D1[115],[D1[116]]=D1[117];[D1[118]]=D1[119];[D1[120]]=D1[121];[D1[122]]=true;[D1[124]]=D1[123],[D1[126]]=false,[D1[128]]=false,[D1[130]]=D1[129],[D1[132]]=D1[131]}
            D1[107] = D1[106].CreateWindow
            D1[107] = D1[107](D1[106],D1[108])
            D1[108] = _F.fn_105
            D1[106] = D1[107].OnDestroy
            D1[106] = D1[106](D1[107],D1[108])
            D1[106] = D1[107].OnClose
            D1[108] = _F.fn_106
            D1[106] = D1[106](D1[107],D1[108])
            D1[108] = _U.fn47
            D1[110] = _U.fn36
            D1[112] = 796615+-788295
            D1[111] = {D1[110](D1[112])}
            D1[109] = D1[108](table.unpack(D1[111]))
            D1[108] = _U.fn47
            D1[111] = _U.fn36
            D1[113] = 661975+-653254
            D1[112] = {D1[111](D1[113])}
            D1[110] = D1[108](table.unpack(D1[112]))
            D1[111] = 381968-381918
            D1[106] = D1[107].CreateTopbarButton
            D1[108] = _F.copyToClipboard
            D1[106] = D1[106](D1[107],D1[109],D1[110],D1[108],D1[111])
            D1[109] = _U.fn47
            D1[111] = _U.fn36
            D1[113] = 53635389%10725360
            D1[112] = {D1[111](D1[113])}
            D1[110] = D1[109](table.unpack(D1[112]))
            D1[109] = _U.fn47
            D1[112] = _U.fn36
            D1[114] = 2518774032%12286660
            D1[113] = {D1[112](D1[114])}
            D1[111] = D1[109](table.unpack(D1[113]))
            D1[109] = _U.fn47
            D1[113] = _U.fn36
            D1[118] = 685721+2475506941
            D1[117] = D1[118]%15665749
            D1[115] = 1012638-D1[117]
            D1[114] = {D1[113](D1[115])}
            D1[112] = D1[109](table.unpack(D1[114]))
            D1[114] = _U.fn47
            D1[116] = _U.fn36
            D1[120] = 2290939615%21461011
            D1[118] = 1189369469%D1[120]
            D1[117] = {D1[116](D1[118])}
            D1[115] = D1[114](table.unpack(D1[117]))
            D1[109] = Color3[D1[115]]
            D1[114] = _U.fn47
            D1[116] = _U.fn36
            D1[123] = 909484+11921591844760
            D1[122] = D1[123]%81654747199
            D1[125] = 851123+1699674244
            D1[124] = D1[125]- -722771
            D1[125] = 15803608%15801553
            D1[123] = D1[124]-D1[125]
            D1[121] = D1[122]%D1[123]
            D1[119] = 94958473098%D1[121]
            D1[118] = D1[119]%7668261
            D1[117] = {D1[116](D1[118])}
            D1[115] = {D1[114](table.unpack(D1[117]))}
            D1[113] = D1[109](table.unpack(D1[115]))
            D1[108] = {[D1[110]]=D1[111],[D1[112]]=D1[113]}
            D1[106] = D1[107].Tag
            D1[106] = D1[106](D1[107],D1[108])
            D1[106] = _U.u_E1
            D1[110] = _U.fn47
            D1[112] = _U.fn36
            D1[114] = 255206021%4557097
            D1[113] = {D1[112](D1[114])}
            D1[111] = D1[110](table.unpack(D1[113]))
            D1[110] = _U.fn47
            D1[113] = _U.fn36
            D1[117] = -1446995- -906113
            D1[115] = 549238+D1[117]
            D1[114] = {D1[113](D1[115])}
            D1[112] = D1[110](table.unpack(D1[114]))
            D1[110] = _U.fn47
            D1[114] = _U.fn36
            D1[118] = 465699+-1158669
            D1[116] = -684500-D1[118]
            D1[115] = {D1[114](D1[116])}
            D1[113] = D1[110](table.unpack(D1[115]))
            D1[110] = _U.fn47
            D1[115] = _U.fn36
            D1[117] = 634406-625877
            D1[116] = {D1[115](D1[117])}
            D1[114] = D1[110](table.unpack(D1[116]))
            D1[110] = _U.fn47
            D1[116] = _U.fn36
            D1[119] = -487968+78545442
            D1[118] = D1[119]%7095327
            D1[117] = {D1[116](D1[118])}
            D1[115] = D1[110](table.unpack(D1[117]))
            D1[109] = {[D1[111]]=D1[112];[D1[113]]=D1[114],[D1[115]]=true}
            D1[108] = D1[106].CreateFolder
            D1[108] = D1[108](D1[106],D1[107],D1[109])
            D1[106] = _U.u_E1
            D1[111] = _U.fn47
            D1[113] = _U.fn36
            D1[115] = 400631+-392042
            D1[114] = {D1[113](D1[115])}
            D1[112] = D1[111](table.unpack(D1[114]))
            D1[111] = _U.fn47
            D1[114] = _U.fn36
            D1[117] = 1079431-416173
            D1[116] = D1[117]+-654937
            D1[115] = {D1[114](D1[116])}
            D1[113] = D1[111](table.unpack(D1[115]))
            D1[111] = _U.fn47
            D1[115] = _U.fn36
            D1[117] = 628133-619663
            D1[116] = {D1[115](D1[117])}
            D1[114] = D1[111](table.unpack(D1[116]))
            D1[111] = _U.fn47
            D1[116] = _U.fn36
            D1[118] = -678271- -686914
            D1[109] = D1[106].CreateFolder
            D1[117] = {D1[116](D1[118])}
            D1[115] = D1[111](table.unpack(D1[117]))
            D1[110] = {[D1[112]]=D1[113];[D1[114]]=D1[115]}
            D1[109] = D1[109](D1[106],D1[107],D1[110])
            D1[106] = _U.u_E1
            D1[112] = _U.fn47
            D1[114] = _U.fn36
            D1[116] = -753386- -761975
            D1[115] = {D1[114](D1[116])}
            D1[113] = D1[112](table.unpack(D1[115]))
            D1[112] = _U.fn47
            D1[115] = _U.fn36
            D1[127] = -383996- -360281
            D1[126] = D1[127]-865094
            D1[124] = -1060343-D1[126]
            D1[125] = 1307270014%6079058
            D1[123] = D1[124]+D1[125]
            D1[121] = -76117-D1[123]
            D1[119] = -448753-D1[121]
            D1[117] = 280392+D1[119]
            D1[116] = {D1[115](D1[117])}
            D1[114] = D1[112](table.unpack(D1[116]))
            D1[112] = _U.fn47
            D1[116] = _U.fn36
            D1[121] = 214384331%2206064
            D1[119] = 330021-D1[121]
            D1[118] = D1[119]- -74572
            D1[117] = {D1[116](D1[118])}
            D1[115] = D1[112](table.unpack(D1[117]))
            D1[112] = _U.fn47
            D1[117] = _U.fn36
            D1[119] = 49279+-41008
            D1[118] = {D1[117](D1[119])}
            D1[116] = D1[112](table.unpack(D1[118]))
            D1[111] = {[D1[113]]=D1[114],[D1[115]]=D1[116]}
            D1[110] = D1[106].CreateFolder
            D1[110] = D1[110](D1[106],D1[107],D1[111])
            D1[106] = _U.u_E1
            D1[113] = _U.fn47
            D1[115] = _U.fn36
            D1[117] = -743960+752549
            D1[116] = {D1[115](D1[117])}
            D1[114] = D1[113](table.unpack(D1[116]))
            D1[113] = _U.fn47
            D1[116] = _U.fn36
            D1[118] = -731977- -740636
            D1[117] = {D1[116](D1[118])}
            D1[115] = D1[113](table.unpack(D1[117]))
            D1[113] = _U.fn47
            D1[117] = _U.fn36
            D1[119] = 465677-457207
            D1[118] = {D1[117](D1[119])}
            D1[116] = D1[113](table.unpack(D1[118]))
            D1[113] = _U.fn47
            D1[118] = _U.fn36
            D1[121] = 935022+2451326710
            D1[120] = D1[121]%12200266
            D1[111] = D1[106].CreateFolder
            D1[119] = {D1[118](D1[120])}
            D1[117] = D1[113](table.unpack(D1[119]))
            D1[112] = {[D1[114]]=D1[115];[D1[116]]=D1[117]}
            D1[111] = D1[111](D1[106],D1[107],D1[112])
            D1[113] = _U.fn47
            D1[115] = _U.fn36
            D1[119] = 2500406035- -806010
            D1[118] = D1[119]%49216700
            D1[119] = 4192146615%16698801
            D1[117] = D1[118]%D1[119]
            D1[116] = {D1[115](D1[117])}
            D1[114] = D1[113](table.unpack(D1[116]))
            D1[113] = _U.fn47
            D1[116] = _U.fn36
            D1[118] = 2286735857%10889179
            D1[117] = {D1[116](D1[118])}
            D1[115] = D1[113](table.unpack(D1[117]))
            D1[113] = _U.fn47
            D1[117] = _U.fn36
            D1[119] = 452743+-444273
            D1[118] = {D1[117](D1[119])}
            D1[116] = D1[113](table.unpack(D1[118]))
            D1[113] = _U.fn47
            D1[118] = _U.fn36
            D1[124] = 544629+-11764
            D1[122] = -739969+D1[124]
            D1[120] = -198575-D1[122]
            D1[119] = {D1[118](D1[120])}
            D1[117] = D1[113](table.unpack(D1[119]))
            D1[112] = {[D1[114]]=D1[115];[D1[116]]=D1[117]}
            D1[106] = D1[108].Tab
            D1[106] = D1[106](D1[108],D1[112])
            D1[114] = _U.fn47
            D1[116] = _U.fn36
            D1[118] = -679565+688154
            D1[117] = {D1[116](D1[118])}
            D1[115] = D1[114](table.unpack(D1[117]))
            D1[114] = _U.fn47
            D1[117] = _U.fn36
            D1[119] = 17616521%8803995
            D1[118] = {D1[117](D1[119])}
            D1[116] = D1[114](table.unpack(D1[118]))
            D1[114] = _U.fn47
            D1[118] = _U.fn36
            D1[120] = 1456413665%10950415
            D1[119] = {D1[118](D1[120])}
            D1[117] = D1[114](table.unpack(D1[119]))
            D1[114] = _U.fn47
            D1[119] = _U.fn36
            D1[121] = 18293-9529
            D1[112] = D1[108].Tab
            D1[120] = {D1[119](D1[121])}
            D1[118] = D1[114](table.unpack(D1[120]))
            D1[113] = {[D1[115]]=D1[116];[D1[117]]=D1[118]}
            D1[112] = D1[112](D1[108],D1[113])
            D1[115] = _U.fn47
            D1[117] = _U.fn36
            D1[127] = 82947-590981
            D1[126] = D1[127]+1611036
            D1[124] = -986449+D1[126]
            D1[123] = D1[124]-585545
            D1[122] = D1[123]- -224352
            D1[121] = D1[122]- -857955
            D1[119] = -604726+D1[121]
            D1[118] = {D1[117](D1[119])}
            D1[116] = D1[115](table.unpack(D1[118]))
            D1[115] = _U.fn47
            D1[118] = _U.fn36
            D1[121] = 183447+-1056540
            D1[122] = 199213+-1080627
            D1[120] = D1[121]-D1[122]
            D1[119] = {D1[118](D1[120])}
            D1[117] = D1[115](table.unpack(D1[119]))
            D1[115] = _U.fn47
            D1[119] = _U.fn36
            D1[121] = 685374-676904
            D1[120] = {D1[119](D1[121])}
            D1[118] = D1[115](table.unpack(D1[120]))
            D1[115] = _U.fn47
            D1[120] = _U.fn36
            D1[113] = D1[109].Tab
            D1[122] = 2383057347%15677952
            D1[121] = {D1[120](D1[122])}
            D1[119] = D1[115](table.unpack(D1[121]))
            D1[114] = {[D1[116]]=D1[117];[D1[118]]=D1[119]}
            D1[113] = D1[113](D1[109],D1[114])
            D1[116] = _U.fn47
            D1[118] = _U.fn36
            D1[123] = 65635+2543941389
            D1[121] = 307818278213%D1[123]
            D1[120] = D1[121]%16693597
            D1[119] = {D1[118](D1[120])}
            D1[117] = D1[116](table.unpack(D1[119]))
            D1[116] = _U.fn47
            D1[119] = _U.fn36
            D1[121] = -269501+278303
            D1[120] = {D1[119](D1[121])}
            D1[118] = D1[116](table.unpack(D1[120]))
            D1[116] = _U.fn47
            D1[120] = _U.fn36
            D1[122] = 925346+-916876
            D1[121] = {D1[120](D1[122])}
            D1[119] = D1[116](table.unpack(D1[121]))
            D1[116] = _U.fn47
            D1[121] = _U.fn36
            D1[126] = -232500+1169178
            D1[127] = 443638727%8361325
            D1[125] = D1[126]-D1[127]
            D1[123] = 456466-D1[125]
            D1[122] = {D1[121](D1[123])}
            D1[120] = D1[116](table.unpack(D1[122]))
            D1[115] = {[D1[117]]=D1[118],[D1[119]]=D1[120]}
            D1[114] = D1[109].Tab
            D1[114] = D1[114](D1[109],D1[115])
            D1[117] = _U.fn47
            D1[119] = _U.fn36
            D1[128] = 625133378749850%9922752207293
            D1[127] = D1[128]-1031101
            D1[126] = D1[127]- -460664
            D1[129] = 431435587349- -1011277
            D1[127] = 59969674664570%D1[129]
            D1[125] = D1[126]%D1[127]
            D1[124] = D1[125]%2344669809
            D1[123] = D1[124]%16295429
            D1[121] = 1623683067%D1[123]
            D1[120] = {D1[119](D1[121])}
            D1[118] = D1[117](table.unpack(D1[120]))
            D1[117] = _U.fn47
            D1[120] = _U.fn36
            D1[126] = 234026-639459
            D1[124] = 125086-D1[126]
            D1[122] = -522157+D1[124]
            D1[121] = {D1[120](D1[122])}
            D1[119] = D1[117](table.unpack(D1[121]))
            D1[117] = _U.fn47
            D1[121] = _U.fn36
            D1[123] = -140448+148918
            D1[122] = {D1[121](D1[123])}
            D1[120] = D1[117](table.unpack(D1[122]))
            D1[117] = _U.fn47
            D1[122] = _U.fn36
            D1[125] = 19227845840%295928302
            D1[126] = -1016279+14126540
            D1[124] = D1[125]%D1[126]
            D1[123] = {D1[122](D1[124])}
            D1[121] = D1[117](table.unpack(D1[123]))
            D1[116] = {[D1[118]]=D1[119],[D1[120]]=D1[121]}
            D1[115] = D1[109].Tab
            D1[115] = D1[115](D1[109],D1[116])
            D1[118] = _U.fn47
            D1[120] = _U.fn36
            D1[123] = 2844633690-691101
            D1[122] = D1[123]%13227600
            D1[121] = {D1[120](D1[122])}
            D1[119] = D1[118](table.unpack(D1[121]))
            D1[118] = _U.fn47
            D1[121] = _U.fn36
            D1[123] = -686644+695063
            D1[122] = {D1[121](D1[123])}
            D1[120] = D1[118](table.unpack(D1[122]))
            D1[118] = _U.fn47
            D1[122] = _U.fn36
            D1[124] = 760504-752034
            D1[123] = {D1[122](D1[124])}
            D1[121] = D1[118](table.unpack(D1[123]))
            D1[118] = _U.fn47
            D1[123] = _U.fn36
            D1[126] = 713451+1105711
            D1[127] = 1443560354%12231644
            D1[125] = D1[126]%D1[127]
            D1[124] = {D1[123](D1[125])}
            D1[122] = D1[118](table.unpack(D1[124]))
            D1[117] = {[D1[119]]=D1[120];[D1[121]]=D1[122]}
            D1[116] = D1[110].Tab
            D1[116] = D1[116](D1[110],D1[117])
            D1[119] = _U.fn47
            D1[121] = _U.fn36
            D1[123] = 730446349%5706545
            D1[122] = {D1[121](D1[123])}
            D1[120] = D1[119](table.unpack(D1[122]))
            D1[119] = _U.fn47
            D1[122] = _U.fn36
            D1[124] = -491720+500229
            D1[123] = {D1[122](D1[124])}
            D1[121] = D1[119](table.unpack(D1[123]))
            D1[119] = _U.fn47
            D1[123] = _U.fn36
            D1[125] = -717799- -726269
            D1[124] = {D1[123](D1[125])}
            D1[122] = D1[119](table.unpack(D1[124]))
            D1[119] = _U.fn47
            D1[124] = _U.fn36
            D1[128] = 142673-678526
            D1[126] = -527228-D1[128]
            D1[125] = {D1[124](D1[126])}
            D1[117] = D1[110].Tab
            D1[123] = D1[119](table.unpack(D1[125]))
            D1[118] = {[D1[120]]=D1[121];[D1[122]]=D1[123]}
            D1[117] = D1[117](D1[110],D1[118])
            D1[120] = _U.fn47
            D1[122] = _U.fn36
            D1[127] = 1057290757%8808702
            D1[126] = D1[127]-118133
            D1[124] = 136973-D1[126]
            D1[123] = {D1[122](D1[124])}
            D1[121] = D1[120](table.unpack(D1[123]))
            D1[120] = _U.fn47
            D1[123] = _U.fn36
            D1[125] = 706170+-697526
            D1[124] = {D1[123](D1[125])}
            D1[122] = D1[120](table.unpack(D1[124]))
            D1[120] = _U.fn47
            D1[124] = _U.fn36
            D1[126] = -928845- -937315
            D1[125] = {D1[124](D1[126])}
            D1[123] = D1[120](table.unpack(D1[125]))
            D1[120] = _U.fn47
            D1[125] = _U.fn36
            D1[118] = D1[111].Tab
            D1[127] = 124047-115291
            D1[126] = {D1[125](D1[127])}
            D1[124] = D1[120](table.unpack(D1[126]))
            D1[119] = {[D1[121]]=D1[122];[D1[123]]=D1[124]}
            D1[118] = D1[118](D1[111],D1[119])
            D1[119] = _U.fn47
            D1[121] = _U.fn36
            D1[123] = 882361-873966
            D1[122] = {D1[121](D1[123])}
            D1[120] = D1[119](table.unpack(D1[122]))
            D1[119] = A()
            _U.u_D1119 = D1[120]
            D1[120] = _U.fn47
            D1[122] = _U.fn36
            D1[128] = -363588- -216471
            D1[127] = D1[128]+4249284903
            D1[126] = D1[127]%23663282
            D1[124] = 388907327%D1[126]
            D1[123] = {D1[122](D1[124])}
            D1[121] = D1[120](table.unpack(D1[123]))
            D1[120] = A()
            _U.u_D1120 = D1[121]
            D1[123] = _U.fn47
            D1[125] = _U.fn36
            D1[127] = 1493262879%9050026
            D1[126] = {D1[125](D1[127])}
            D1[124] = D1[123](table.unpack(D1[126]))
            D1[123] = _U.fn47
            D1[126] = _U.fn36
            D1[128] = 2594535712%15536089
            D1[127] = {D1[126](D1[128])}
            D1[125] = D1[123](table.unpack(D1[127]))
            D1[123] = _U.fn47
            D1[127] = _U.fn36
            D1[129] = 1835625295%8658568
            D1[128] = {D1[127](D1[129])}
            D1[126] = D1[123](table.unpack(D1[128]))
            D1[123] = _U.fn47
            D1[128] = _U.fn36
            D1[130] = 830929+-822068
            D1[129] = {D1[128](D1[130])}
            D1[127] = D1[123](table.unpack(D1[129]))
            D1[123] = _U.fn47
            D1[129] = _U.fn36
            D1[134] = -729864+67121
            D1[133] = D1[134]+927702
            D1[131] = -256671+D1[133]
            D1[130] = {D1[129](D1[131])}
            D1[128] = D1[123](table.unpack(D1[130]))
            D1[123] = _U.fn47
            D1[130] = _U.fn36
            D1[132] = 1624562025%10028108
            D1[131] = {D1[130](D1[132])}
            D1[129] = D1[123](table.unpack(D1[131]))
            D1[122] = {[D1[124]]=D1[125],[D1[126]]=D1[127];[D1[128]]=D1[129]}
            D1[121] = D1[106].Paragraph
            D1[121] = D1[121](D1[106],D1[122])
            D1[121] = D1[106].Divider
            D1[121] = D1[121](D1[106])
            D1[123] = _U.fn47
            D1[125] = _U.fn36
            D1[127] = -864638- -873227
            D1[126] = {D1[125](D1[127])}
            D1[124] = D1[123](table.unpack(D1[126]))
            D1[123] = _U.fn47
            D1[126] = _U.fn36
            D1[132] = 3124599854226%148790685499
            D1[131] = D1[132]%578964613
            D1[129] = 757187+D1[131]
            D1[128] = D1[129]%6426430
            D1[127] = {D1[126](D1[128])}
            D1[125] = D1[123](table.unpack(D1[127]))
            D1[123] = _U.fn47
            D1[127] = _U.fn36
            D1[129] = 146967908%6389523
            D1[128] = {D1[127](D1[129])}
            D1[126] = D1[123](table.unpack(D1[128]))
            D1[123] = _U.fn47
            D1[128] = _U.fn36
            D1[130] = 233222507%4400258
            D1[129] = {D1[128](D1[130])}
            D1[127] = D1[123](table.unpack(D1[129]))
            D1[123] = _U.fn47
            D1[129] = _U.fn36
            D1[133] = -802692- -583889
            D1[132] = D1[133]+366265
            D1[133] = 278280+-416869
            D1[131] = D1[132]+D1[133]
            D1[130] = {D1[129](D1[131])}
            D1[128] = D1[123](table.unpack(D1[130]))
            D1[123] = _U.fn47
            D1[130] = _U.fn36
            D1[132] = -127949+136404
            D1[131] = {D1[130](D1[132])}
            D1[129] = D1[123](table.unpack(D1[131]))
            D1[123] = _U.fn47
            D1[131] = _U.fn36
            D1[133] = 1335610797%12600021
            D1[132] = {D1[131](D1[133])}
            D1[130] = D1[123](table.unpack(D1[132]))
            D1[131] = _U.u_D130
            D1[132] = _U.fn47
            D1[134] = _U.fn36
            D1[140] = -310796+14065950
            D1[138] = 71472+D1[140]
            D1[136] = 2640894021%D1[138]
            D1[135] = {D1[134](D1[136])}
            D1[133] = D1[132](table.unpack(D1[135]))
            D1[123] = D1[131][D1[133]]
            D1[131] = _U.fn47
            D1[133] = _U.fn36
            D1[137] = 993392+955930055
            D1[136] = D1[137]%4471583
            D1[135] = D1[136]- -3867
            D1[134] = {D1[133](D1[135])}
            D1[132] = D1[131](table.unpack(D1[134]))
            D1[131] = _F.fn_108
            D1[121] = D1[106].Toggle
            D1[122] = {[D1[124]]=D1[125],[D1[126]]=D1[127],[D1[128]]=D1[129];[D1[130]]=D1[123],[D1[132]]=D1[131]}
            D1[121] = D1[121](D1[106],D1[122])
            D1[121] = D1[106].Divider
            D1[121] = D1[121](D1[106])
            D1[123] = _U.fn47
            D1[125] = _U.fn36
            D1[128] = -727026+145071
            D1[127] = D1[128]- -590544
            D1[126] = {D1[125](D1[127])}
            D1[124] = D1[123](table.unpack(D1[126]))
            D1[123] = _U.fn47
            D1[126] = _U.fn36
            D1[130] = 46288-409130
            D1[128] = -354263-D1[130]
            D1[127] = {D1[126](D1[128])}
            D1[125] = D1[123](table.unpack(D1[127]))
            D1[123] = _U.fn47
            D1[127] = _U.fn36
            D1[132] = -103586+-561552
            D1[130] = 221206-D1[132]
            D1[134] = -2216903- -965401
            D1[132] = 438163+D1[134]
            D1[131] = D1[132]+-64126
            D1[129] = D1[130]+D1[131]
            D1[128] = {D1[127](D1[129])}
            D1[126] = D1[123](table.unpack(D1[128]))
            D1[123] = _U.fn47
            D1[128] = _U.fn36
            D1[130] = 106833+-98432
            D1[129] = {D1[128](D1[130])}
            D1[127] = D1[123](table.unpack(D1[129]))
            D1[123] = _U.fn47
            D1[129] = _U.fn36
            D1[131] = 590128+-581255
            D1[130] = {D1[129](D1[131])}
            D1[128] = D1[123](table.unpack(D1[130]))
            D1[123] = _U.fn47
            D1[130] = _U.fn36
            D1[132] = 2898861248%16194709
            D1[131] = {D1[130](D1[132])}
            D1[129] = D1[123](table.unpack(D1[131]))
            D1[123] = _U.fn47
            D1[131] = _U.fn36
            D1[135] = -1050447- -230861
            D1[133] = 828157+D1[135]
            D1[132] = {D1[131](D1[133])}
            D1[130] = D1[123](table.unpack(D1[132]))
            D1[131] = _U.u_D130
            D1[132] = _U.fn47
            D1[134] = _U.fn36
            D1[136] = 219362+-211025
            D1[135] = {D1[134](D1[136])}
            D1[133] = D1[132](table.unpack(D1[135]))
            D1[123] = D1[131][D1[133]]
            D1[131] = _U.fn47
            D1[133] = _U.fn36
            D1[138] = 836806624%3332097
            D1[136] = -343514-D1[138]
            D1[135] = D1[136]+802343
            D1[121] = D1[106].Toggle
            D1[134] = {D1[133](D1[135])}
            D1[132] = D1[131](table.unpack(D1[134]))
            D1[131] = _F.fn_109
            D1[122] = {[D1[124]]=D1[125],[D1[126]]=D1[127];[D1[128]]=D1[129];[D1[130]]=D1[123],[D1[132]]=D1[131]}
            D1[121] = D1[121](D1[106],D1[122])
            D1[123] = _U.fn47
            D1[125] = _U.fn36
            D1[130] = 958072+-1794078
            D1[129] = D1[130]+1181137
            D1[127] = 353720-D1[129]
            D1[126] = {D1[125](D1[127])}
            D1[124] = D1[123](table.unpack(D1[126]))
            D1[123] = _U.fn47
            D1[126] = _U.fn36
            D1[128] = -546515- -555165
            D1[127] = {D1[126](D1[128])}
            D1[125] = D1[123](table.unpack(D1[127]))
            D1[123] = _U.fn47
            D1[127] = _U.fn36
            D1[129] = 735616+-726737
            D1[128] = {D1[127](D1[129])}
            D1[126] = D1[123](table.unpack(D1[128]))
            D1[123] = _U.fn47
            D1[128] = _U.fn36
            D1[130] = 533815046%6431403
            D1[129] = {D1[128](D1[130])}
            D1[127] = D1[123](table.unpack(D1[129]))
            D1[123] = _U.fn47
            D1[129] = _U.fn36
            D1[136] = -539028+43522
            D1[134] = -396407-D1[136]
            D1[132] = -133489+D1[134]
            D1[131] = D1[132]- -43263
            D1[130] = {D1[129](D1[131])}
            D1[128] = D1[123](table.unpack(D1[130]))
            D1[123] = _U.fn47
            D1[130] = _U.fn36
            D1[132] = -747604- -756009
            D1[131] = {D1[130](D1[132])}
            D1[129] = D1[123](table.unpack(D1[131]))
            D1[123] = _U.fn47
            D1[131] = _U.fn36
            D1[135] = 1430214548%15601929
            D1[133] = 1837273844%D1[135]
            D1[132] = {D1[131](D1[133])}
            D1[130] = D1[123](table.unpack(D1[132]))
            D1[131] = _U.fn47
            D1[133] = _U.fn36
            D1[137] = 994054-864727
            D1[135] = 137785-D1[137]
            D1[134] = {D1[133](D1[135])}
            D1[132] = D1[131](table.unpack(D1[134]))
            D1[131] = _U.fn47
            D1[134] = _U.fn36
            D1[136] = -617679+625889
            D1[135] = {D1[134](D1[136])}
            D1[133] = D1[131](table.unpack(D1[135]))
            D1[131] = _U.fn47
            D1[135] = _U.fn36
            D1[137] = -523224- -531450
            D1[136] = {D1[135](D1[137])}
            D1[134] = {D1[131](table.unpack(D1[136]))}
            D1[123] = {D1[132];D1[133],table.unpack(D1[134])}
            D1[131] = _U.fn47
            D1[133] = _U.fn36
            D1[137] = 3493375-161819
            D1[135] = 286522387%D1[137]
            D1[134] = {D1[133](D1[135])}
            D1[132] = D1[131](table.unpack(D1[134]))
            D1[133] = _U.u_D130
            D1[134] = _U.fn47
            D1[136] = _U.fn36
            D1[138] = 55124-46719
            D1[137] = {D1[136](D1[138])}
            D1[135] = D1[134](table.unpack(D1[137]))
            D1[131] = D1[133][D1[135]]
            D1[133] = _U.fn47
            D1[135] = _U.fn36
            D1[139] = 559357+-469663
            D1[137] = -81142+D1[139]
            D1[136] = {D1[135](D1[137])}
            D1[134] = D1[133](table.unpack(D1[136]))
            D1[133] = _F.fn_110
            D1[121] = D1[106].Dropdown
            D1[122] = {[D1[124]]=D1[125];[D1[126]]=D1[127],[D1[128]]=D1[129],[D1[130]]=D1[123];[D1[132]]=D1[131],[D1[134]]=D1[133]}
            D1[121] = D1[121](D1[106],D1[122])
            D1[123] = _U.fn47
            D1[125] = _U.fn36
            D1[128] = 2159633137%13665662
            D1[127] = D1[128]+-449952
            D1[126] = {D1[125](D1[127])}
            D1[124] = D1[123](table.unpack(D1[126]))
            D1[123] = _U.fn47
            D1[126] = _U.fn36
            D1[128] = 766081-757370
            D1[127] = {D1[126](D1[128])}
            D1[125] = D1[123](table.unpack(D1[127]))
            D1[123] = _U.fn47
            D1[127] = _U.fn36
            D1[130] = -1226501- -316394
            D1[129] = D1[130]+918986
            D1[128] = {D1[127](D1[129])}
            D1[126] = D1[123](table.unpack(D1[128]))
            D1[123] = _U.fn47
            D1[128] = _U.fn36
            D1[130] = -1055- -9838
            D1[129] = {D1[128](D1[130])}
            D1[127] = D1[123](table.unpack(D1[129]))
            D1[123] = _U.fn47
            D1[129] = _U.fn36
            D1[131] = 734089643%4218855
            D1[130] = {D1[129](D1[131])}
            D1[128] = D1[123](table.unpack(D1[130]))
            D1[123] = _U.fn47
            D1[130] = _U.fn36
            D1[132] = 698448-689956
            D1[131] = {D1[130](D1[132])}
            D1[129] = D1[123](table.unpack(D1[131]))
            D1[123] = _U.fn47
            D1[131] = _U.fn36
            D1[133] = 1217334619%8225176
            D1[132] = {D1[131](D1[133])}
            D1[130] = D1[123](table.unpack(D1[132]))
            D1[131] = _U.u_D130
            D1[132] = _U.fn47
            D1[134] = _U.fn36
            D1[136] = 419553-411061
            D1[135] = {D1[134](D1[136])}
            D1[133] = D1[132](table.unpack(D1[135]))
            D1[123] = D1[131][D1[133]]
            D1[131] = _U.fn47
            D1[133] = _U.fn36
            D1[135] = -576677- -585229
            D1[134] = {D1[133](D1[135])}
            D1[132] = D1[131](table.unpack(D1[134]))
            D1[131] = _F.fn_111
            D1[122] = {[D1[124]]=D1[125];[D1[126]]=D1[127];[D1[128]]=D1[129];[D1[130]]=D1[123],[D1[132]]=D1[131]}
            D1[121] = D1[106].Toggle
            D1[121] = D1[121](D1[106],D1[122])
            D1[123] = _U.fn47
            D1[125] = _U.fn36
            D1[127] = 972508+-963919
            D1[126] = {D1[125](D1[127])}
            D1[124] = D1[123](table.unpack(D1[126]))
            D1[123] = _U.fn47
            D1[126] = _U.fn36
            D1[131] = 14663-483600
            D1[129] = -154134+D1[131]
            D1[128] = D1[129]+631290
            D1[127] = {D1[126](D1[128])}
            D1[125] = D1[123](table.unpack(D1[127]))
            D1[123] = _U.fn47
            D1[127] = _U.fn36
            D1[131] = 74911-559002
            D1[135] = 340434382-736448
            D1[133] = -946525+D1[135]
            D1[132] = D1[133]%2907904
            D1[130] = D1[131]+D1[132]
            D1[129] = D1[130]+-941575
            D1[128] = {D1[127](D1[129])}
            D1[126] = D1[123](table.unpack(D1[128]))
            D1[123] = _U.fn47
            D1[128] = _U.fn36
            D1[132] = 580083548%8650714
            D1[130] = -477112+D1[132]
            D1[129] = {D1[128](D1[130])}
            D1[127] = D1[123](table.unpack(D1[129]))
            D1[123] = _U.fn47
            D1[129] = _U.fn36
            D1[131] = 608840586%2999171
            D1[130] = {D1[129](D1[131])}
            D1[128] = D1[123](table.unpack(D1[130]))
            D1[123] = _U.fn47
            D1[130] = _U.fn36
            D1[132] = -84232- -92601
            D1[131] = {D1[130](D1[132])}
            D1[129] = D1[123](table.unpack(D1[131]))
            D1[123] = _U.fn47
            D1[131] = _U.fn36
            D1[139] = 985411-341223
            D1[137] = 599260-D1[139]
            D1[135] = 28605+D1[137]
            D1[133] = 24894+D1[135]
            D1[132] = {D1[131](D1[133])}
            D1[130] = D1[123](table.unpack(D1[132]))
            D1[131] = _U.u_D130
            D1[132] = _U.fn47
            D1[134] = _U.fn36
            D1[136] = -13514- -21883
            D1[135] = {D1[134](D1[136])}
            D1[133] = D1[132](table.unpack(D1[135]))
            D1[123] = D1[131][D1[133]]
            D1[131] = _U.fn47
            D1[133] = _U.fn36
            D1[135] = 3115556030%15050954
            D1[134] = {D1[133](D1[135])}
            D1[132] = D1[131](table.unpack(D1[134]))
            D1[131] = _F.fn_112
            D1[122] = {[D1[124]]=D1[125],[D1[126]]=D1[127],[D1[128]]=D1[129],[D1[130]]=D1[123];[D1[132]]=D1[131]}
            D1[121] = D1[106].Toggle
            D1[121] = D1[121](D1[106],D1[122])
            D1[123] = _U.fn47
            D1[125] = _U.fn36
            D1[127] = 903915-895326
            D1[126] = {D1[125](D1[127])}
            D1[124] = D1[123](table.unpack(D1[126]))
            D1[123] = _U.fn47
            D1[126] = _U.fn36
            D1[128] = 803548-795151
            D1[127] = {D1[126](D1[128])}
            D1[125] = D1[123](table.unpack(D1[127]))
            D1[123] = _U.fn47
            D1[127] = _U.fn36
            D1[129] = 440140-431261
            D1[128] = {D1[127](D1[129])}
            D1[126] = D1[123](table.unpack(D1[128]))
            D1[123] = _U.fn47
            D1[128] = _U.fn36
            D1[132] = 361968-158193
            D1[130] = -194990+D1[132]
            D1[129] = {D1[128](D1[130])}
            D1[127] = D1[123](table.unpack(D1[129]))
            D1[123] = _U.fn47
            D1[129] = _U.fn36
            D1[131] = 51255+-42382
            D1[130] = {D1[129](D1[131])}
            D1[128] = D1[123](table.unpack(D1[130]))
            D1[123] = _U.fn47
            D1[130] = _U.fn36
            D1[132] = 114049-105629
            D1[131] = {D1[130](D1[132])}
            D1[129] = D1[123](table.unpack(D1[131]))
            D1[123] = _U.fn47
            D1[131] = _U.fn36
            D1[135] = 22866670253451%197126557985
            D1[134] = D1[135]%2346672399
            D1[133] = D1[134]%13308338
            D1[132] = {D1[131](D1[133])}
            D1[130] = D1[123](table.unpack(D1[132]))
            D1[131] = _U.u_D130
            D1[132] = _U.fn47
            D1[134] = _U.fn36
            D1[136] = 460247092%4301296
            D1[135] = {D1[134](D1[136])}
            D1[133] = D1[132](table.unpack(D1[135]))
            D1[123] = D1[131][D1[133]]
            D1[131] = _U.fn47
            D1[133] = _U.fn36
            D1[137] = 748753-607517
            D1[138] = 1629632060%13351567
            D1[136] = D1[137]+D1[138]
            D1[135] = D1[136]+-873570
            D1[134] = {D1[133](D1[135])}
            D1[121] = D1[106].Toggle
            D1[132] = D1[131](table.unpack(D1[134]))
            D1[131] = _F.fn_113
            D1[122] = {[D1[124]]=D1[125];[D1[126]]=D1[127];[D1[128]]=D1[129];[D1[130]]=D1[123],[D1[132]]=D1[131]}
            D1[121] = D1[121](D1[106],D1[122])
            D1[123] = _U.fn47
            D1[125] = _U.fn36
            D1[127] = -727977- -736566
            D1[126] = {D1[125](D1[127])}
            D1[124] = D1[123](table.unpack(D1[126]))
            D1[123] = _U.fn47
            D1[126] = _U.fn36
            D1[128] = 619960-611436
            D1[127] = {D1[126](D1[128])}
            D1[125] = D1[123](table.unpack(D1[127]))
            D1[123] = _U.fn47
            D1[127] = _U.fn36
            D1[129] = -25042+33921
            D1[128] = {D1[127](D1[129])}
            D1[126] = D1[123](table.unpack(D1[128]))
            D1[123] = _U.fn47
            D1[128] = _U.fn36
            D1[130] = -106998- -115630
            D1[129] = {D1[128](D1[130])}
            D1[127] = D1[123](table.unpack(D1[129]))
            D1[123] = _U.fn47
            D1[129] = _U.fn36
            D1[133] = -21941+-1626309
            D1[132] = D1[133]- -1043284
            D1[133] = 412395-1025649
            D1[131] = D1[132]-D1[133]
            D1[130] = {D1[129](D1[131])}
            D1[128] = D1[123](table.unpack(D1[130]))
            D1[123] = _U.fn47
            D1[130] = _U.fn36
            D1[134] = -805293+238643
            D1[121] = D1[106].Paragraph
            D1[132] = -557904-D1[134]
            D1[131] = {D1[130](D1[132])}
            D1[129] = D1[123](table.unpack(D1[131]))
            D1[122] = {[D1[124]]=D1[125],[D1[126]]=D1[127],[D1[128]]=D1[129]}
            D1[121] = D1[121](D1[106],D1[122])
            D1[122] = A()
            _U.u_D1122 = D1[121]
            D1[124] = _U.fn47
            D1[126] = _U.fn36
            D1[130] = 4178886-374587
            D1[128] = 209245034%D1[130]
            D1[127] = {D1[126](D1[128])}
            D1[125] = D1[124](table.unpack(D1[127]))
            D1[124] = _U.fn47
            D1[127] = _U.fn36
            D1[131] = 459506-138291
            D1[129] = -312605+D1[131]
            D1[128] = {D1[127](D1[129])}
            D1[126] = D1[124](table.unpack(D1[128]))
            D1[124] = _U.fn47
            D1[128] = _U.fn36
            D1[130] = -208318+217197
            D1[129] = {D1[128](D1[130])}
            D1[127] = D1[124](table.unpack(D1[129]))
            D1[124] = _U.fn47
            D1[129] = _U.fn36
            D1[131] = -344213- -352845
            D1[130] = {D1[129](D1[131])}
            D1[128] = D1[124](table.unpack(D1[130]))
            D1[124] = _U.fn47
            D1[130] = _U.fn36
            D1[136] = 181425+-1270514
            D1[139] = 700793+-526338
            D1[137] = -908764+D1[139]
            D1[135] = D1[136]-D1[137]
            D1[134] = D1[135]- -839151
            D1[133] = D1[134]+408886535
            D1[132] = D1[133]%2286942
            D1[131] = {D1[130](D1[132])}
            D1[129] = D1[124](table.unpack(D1[131]))
            D1[124] = _U.fn47
            D1[131] = _U.fn36
            D1[133] = -1011069+1019318
            D1[132] = {D1[131](D1[133])}
            D1[130] = D1[124](table.unpack(D1[132]))
            D1[121] = D1[106].Paragraph
            D1[123] = {[D1[125]]=D1[126];[D1[127]]=D1[128],[D1[129]]=D1[130]}
            D1[121] = D1[121](D1[106],D1[123])
            D1[123] = A()
            _U.u_D1123 = D1[121]
            D1[125] = _U.fn47
            D1[127] = _U.fn36
            D1[133] = -315381+912696
            D1[131] = -491951+D1[133]
            D1[129] = -96775+D1[131]
            D1[128] = {D1[127](D1[129])}
            D1[126] = D1[125](table.unpack(D1[128]))
            D1[125] = _U.fn47
            D1[128] = _U.fn36
            D1[132] = 115584+-227907
            D1[130] = -103792-D1[132]
            D1[129] = {D1[128](D1[130])}
            D1[127] = D1[125](table.unpack(D1[129]))
            D1[125] = _U.fn47
            D1[129] = _U.fn36
            D1[131] = 1133926283%10697334
            D1[130] = {D1[129](D1[131])}
            D1[128] = D1[125](table.unpack(D1[130]))
            D1[125] = _U.fn47
            D1[130] = _U.fn36
            D1[137] = 529614+-898999
            D1[141] = -1249245- -346604
            D1[139] = 1302368999-D1[141]
            D1[138] = D1[139]%12734540
            D1[136] = D1[137]+D1[138]
            D1[134] = 103104396%D1[136]
            D1[132] = 558261625%D1[134]
            D1[131] = {D1[130](D1[132])}
            D1[129] = D1[125](table.unpack(D1[131]))
            D1[125] = _U.fn47
            D1[131] = _U.fn36
            D1[133] = 902975+-894687
            D1[132] = {D1[131](D1[133])}
            D1[130] = D1[125](table.unpack(D1[132]))
            D1[125] = _U.fn47
            D1[132] = _U.fn36
            D1[134] = 376925-368161
            D1[121] = D1[112].Paragraph
            D1[133] = {D1[132](D1[134])}
            D1[131] = D1[125](table.unpack(D1[133]))
            D1[124] = {[D1[126]]=D1[127];[D1[128]]=D1[129];[D1[130]]=D1[131]}
            D1[121] = D1[121](D1[112],D1[124])
            D1[121] = D1[112].Divider
            D1[121] = D1[121](D1[112])
            D1[125] = _U.fn47
            D1[127] = _U.fn36
            D1[129] = -163201+171790
            D1[128] = {D1[127](D1[129])}
            D1[126] = D1[125](table.unpack(D1[128]))
            D1[125] = _U.fn47
            D1[128] = _U.fn36
            D1[130] = -18214- -26574
            D1[129] = {D1[128](D1[130])}
            D1[127] = D1[125](table.unpack(D1[129]))
            D1[125] = _U.fn47
            D1[129] = _U.fn36
            D1[133] = -534032-149444
            D1[131] = -674597-D1[133]
            D1[130] = {D1[129](D1[131])}
            D1[128] = D1[125](table.unpack(D1[130]))
            D1[125] = _U.fn47
            D1[130] = _U.fn36
            D1[133] = 287808+517639
            D1[132] = D1[133]-796836
            D1[131] = {D1[130](D1[132])}
            D1[129] = D1[125](table.unpack(D1[131]))
            D1[125] = _U.fn47
            D1[131] = _U.fn36
            D1[133] = 461243-452370
            D1[132] = {D1[131](D1[133])}
            D1[130] = D1[125](table.unpack(D1[132]))
            D1[125] = _U.fn47
            D1[132] = _U.fn36
            D1[134] = -294941+303270
            D1[133] = {D1[132](D1[134])}
            D1[131] = D1[125](table.unpack(D1[133]))
            D1[125] = _U.fn47
            D1[133] = _U.fn36
            D1[135] = -624636- -633207
            D1[134] = {D1[133](D1[135])}
            D1[132] = D1[125](table.unpack(D1[134]))
            D1[133] = _U.u_D130
            D1[134] = _U.fn47
            D1[136] = _U.fn36
            D1[138] = 516530929%2608700
            D1[137] = {D1[136](D1[138])}
            D1[135] = D1[134](table.unpack(D1[137]))
            D1[125] = D1[133][D1[135]]
            D1[133] = _U.fn47
            D1[135] = _U.fn36
            D1[137] = -99987+108539
            D1[136] = {D1[135](D1[137])}
            D1[134] = D1[133](table.unpack(D1[136]))
            D1[133] = _F.fn_114
            D1[121] = D1[112].Toggle
            D1[124] = {[D1[126]]=D1[127];[D1[128]]=D1[129],[D1[130]]=D1[131],[D1[132]]=D1[125];[D1[134]]=D1[133]}
            D1[121] = D1[121](D1[112],D1[124])
            D1[125] = _U.fn47
            D1[127] = _U.fn36
            D1[129] = -293846+302435
            D1[128] = {D1[127](D1[129])}
            D1[126] = D1[125](table.unpack(D1[128]))
            D1[125] = _U.fn47
            D1[128] = _U.fn36
            D1[134] = 667184+-884682
            D1[132] = -355037+D1[134]
            D1[130] = 581383+D1[132]
            D1[129] = {D1[128](D1[130])}
            D1[127] = D1[125](table.unpack(D1[129]))
            D1[125] = _U.fn47
            D1[129] = _U.fn36
            D1[131] = -343531- -352410
            D1[130] = {D1[129](D1[131])}
            D1[128] = D1[125](table.unpack(D1[130]))
            D1[125] = _U.fn47
            D1[130] = _U.fn36
            D1[132] = -728240- -736799
            D1[131] = {D1[130](D1[132])}
            D1[129] = D1[125](table.unpack(D1[131]))
            D1[125] = _U.fn47
            D1[131] = _U.fn36
            D1[134] = 4079555497%163476574
            D1[133] = D1[134]%2787658
            D1[132] = {D1[131](D1[133])}
            D1[130] = D1[125](table.unpack(D1[132]))
            D1[125] = _U.fn47
            D1[132] = _U.fn36
            D1[134] = -581442+589905
            D1[133] = {D1[132](D1[134])}
            D1[131] = D1[125](table.unpack(D1[133]))
            D1[125] = _U.fn47
            D1[133] = _U.fn36
            D1[137] = 767923- -209906
            D1[135] = -969386+D1[137]
            D1[134] = {D1[133](D1[135])}
            D1[132] = D1[125](table.unpack(D1[134]))
            D1[125] = -191137- -191142
            D1[133] = _U.fn47
            D1[135] = _U.fn36
            D1[137] = -477350+485921
            D1[136] = {D1[135](D1[137])}
            D1[134] = D1[133](table.unpack(D1[136]))
            D1[135] = _U.fn47
            D1[137] = _U.fn36
            D1[139] = -89551+97819
            D1[138] = {D1[137](D1[139])}
            D1[136] = D1[135](table.unpack(D1[138]))
            D1[137] = 2586904359- -361417
            D1[135] = D1[137]%13762052
            D1[137] = _U.fn47
            D1[139] = _U.fn36
            D1[142] = -53216+156972766
            D1[141] = D1[142]%1153755
            D1[140] = {D1[139](D1[141])}
            D1[138] = D1[137](table.unpack(D1[140]))
            D1[137] = 93392372%2918506
            D1[139] = _U.fn47
            D1[141] = _U.fn36
            D1[145] = -423273+10920015
            D1[143] = 640309960%D1[145]
            D1[142] = {D1[141](D1[143])}
            D1[140] = D1[139](table.unpack(D1[142]))
            D1[141] = _U.u_D130
            D1[142] = _U.fn47
            D1[144] = _U.fn36
            D1[146] = 1124925578%13234319
            D1[145] = {D1[144](D1[146])}
            D1[143] = D1[142](table.unpack(D1[145]))
            D1[139] = D1[141][D1[143]]
            D1[133] = {[D1[136]]=D1[135];[D1[138]]=D1[137],[D1[140]]=D1[139]}
            D1[135] = _U.fn47
            D1[137] = _U.fn36
            D1[139] = -851162- -859714
            D1[138] = {D1[137](D1[139])}
            D1[136] = D1[135](table.unpack(D1[138]))
            D1[135] = _F.fn_115
            D1[124] = {[D1[126]]=D1[127];[D1[128]]=D1[129],[D1[130]]=D1[131],[D1[132]]=D1[125],[D1[134]]=D1[133];[D1[136]]=D1[135]}
            D1[121] = D1[112].Slider
            D1[121] = D1[121](D1[112],D1[124])
            D1[125] = _U.fn47
            D1[127] = _U.fn36
            D1[129] = 1047024-1038435
            D1[128] = {D1[127](D1[129])}
            D1[126] = D1[125](table.unpack(D1[128]))
            D1[125] = _U.fn47
            D1[128] = _U.fn36
            D1[130] = 974740662%9283164
            D1[129] = {D1[128](D1[130])}
            D1[127] = D1[125](table.unpack(D1[129]))
            D1[125] = _U.fn47
            D1[129] = _U.fn36
            D1[131] = 121732-112853
            D1[130] = {D1[129](D1[131])}
            D1[128] = D1[125](table.unpack(D1[130]))
            D1[125] = _U.fn47
            D1[130] = _U.fn36
            D1[132] = 2134- -6319
            D1[131] = {D1[130](D1[132])}
            D1[129] = D1[125](table.unpack(D1[131]))
            D1[125] = _U.fn47
            D1[131] = _U.fn36
            D1[133] = 12714198%2541065
            D1[132] = {D1[131](D1[133])}
            D1[130] = D1[125](table.unpack(D1[132]))
            D1[125] = _U.fn47
            D1[132] = _U.fn36
            D1[134] = 597750+-588952
            D1[133] = {D1[132](D1[134])}
            D1[131] = D1[125](table.unpack(D1[133]))
            D1[125] = _U.fn47
            D1[133] = _U.fn36
            D1[136] = 1582196996-779177
            D1[135] = D1[136]%16473013
            D1[134] = {D1[133](D1[135])}
            D1[132] = D1[125](table.unpack(D1[134]))
            D1[133] = _U.u_D130
            D1[134] = _U.fn47
            D1[136] = _U.fn36
            D1[142] = -802364- -888650
            D1[140] = -762756+D1[142]
            D1[139] = D1[140]+694354790
            D1[138] = D1[139]%14758926
            D1[137] = {D1[136](D1[138])}
            D1[135] = D1[134](table.unpack(D1[137]))
            D1[125] = D1[133][D1[135]]
            D1[133] = _U.fn47
            D1[135] = _U.fn36
            D1[137] = -611875- -620427
            D1[136] = {D1[135](D1[137])}
            D1[134] = D1[133](table.unpack(D1[136]))
            D1[121] = D1[112].Toggle
            D1[133] = _F.fn_116
            D1[124] = {[D1[126]]=D1[127],[D1[128]]=D1[129],[D1[130]]=D1[131],[D1[132]]=D1[125],[D1[134]]=D1[133]}
            D1[121] = D1[121](D1[112],D1[124])
            D1[121] = D1[112].Divider
            D1[121] = D1[121](D1[112])
            D1[125] = _U.fn47
            D1[127] = _U.fn36
            D1[129] = -654143- -662732
            D1[128] = {D1[127](D1[129])}
            D1[126] = D1[125](table.unpack(D1[128]))
            D1[125] = _U.fn47
            D1[128] = _U.fn36
            D1[133] = 1968197871%12372010
            D1[134] = 673964+-2641468
            D1[132] = D1[133]+D1[134]
            D1[130] = 927697+D1[132]
            D1[129] = {D1[128](D1[130])}
            D1[127] = D1[125](table.unpack(D1[129]))
            D1[125] = _U.fn47
            D1[129] = _U.fn36
            D1[131] = 881720-872841
            D1[130] = {D1[129](D1[131])}
            D1[128] = D1[125](table.unpack(D1[130]))
            D1[125] = _U.fn47
            D1[130] = _U.fn36
            D1[132] = -918908- -927560
            D1[131] = {D1[130](D1[132])}
            D1[129] = D1[125](table.unpack(D1[131]))
            D1[125] = _U.fn47
            D1[131] = _U.fn36
            D1[133] = 1012501+-1003628
            D1[132] = {D1[131](D1[133])}
            D1[130] = D1[125](table.unpack(D1[132]))
            D1[125] = _U.fn47
            D1[132] = _U.fn36
            D1[134] = 619818+-611495
            D1[133] = {D1[132](D1[134])}
            D1[131] = D1[125](table.unpack(D1[133]))
            D1[125] = _U.fn47
            D1[133] = _U.fn36
            D1[139] = 903740+-2048573
            D1[137] = 211760+D1[139]
            D1[135] = -924502-D1[137]
            D1[134] = {D1[133](D1[135])}
            D1[132] = D1[125](table.unpack(D1[134]))
            D1[133] = _U.u_D130
            D1[134] = _U.fn47
            D1[136] = _U.fn36
            D1[140] = 404029-669012
            D1[138] = 273306+D1[140]
            D1[137] = {D1[136](D1[138])}
            D1[135] = D1[134](table.unpack(D1[137]))
            D1[125] = D1[133][D1[135]]
            D1[133] = _U.fn47
            D1[135] = _U.fn36
            D1[137] = -750519- -759071
            D1[136] = {D1[135](D1[137])}
            D1[134] = D1[133](table.unpack(D1[136]))
            D1[133] = _F.fn_117
            D1[124] = {[D1[126]]=D1[127];[D1[128]]=D1[129];[D1[130]]=D1[131];[D1[132]]=D1[125];[D1[134]]=D1[133]}
            D1[121] = D1[112].Toggle
            D1[121] = D1[121](D1[112],D1[124])
            D1[125] = _U.fn47
            D1[127] = _U.fn36
            D1[129] = 1010319-1001730
            D1[128] = {D1[127](D1[129])}
            D1[126] = D1[125](table.unpack(D1[128]))
            D1[125] = _U.fn47
            D1[128] = _U.fn36
            D1[130] = 399590-390861
            D1[129] = {D1[128](D1[130])}
            D1[127] = D1[125](table.unpack(D1[129]))
            D1[125] = _U.fn47
            D1[129] = _U.fn36
            D1[131] = 830710755%4418627
            D1[130] = {D1[129](D1[131])}
            D1[128] = D1[125](table.unpack(D1[130]))
            D1[125] = _U.fn47
            D1[130] = _U.fn36
            D1[132] = 928750704%14741943
            D1[131] = {D1[130](D1[132])}
            D1[129] = D1[125](table.unpack(D1[131]))
            D1[125] = _U.fn47
            D1[131] = _U.fn36
            D1[133] = 298363+-289490
            D1[132] = {D1[131](D1[133])}
            D1[130] = D1[125](table.unpack(D1[132]))
            D1[125] = _U.fn47
            D1[132] = _U.fn36
            D1[134] = -84498- -93162
            D1[133] = {D1[132](D1[134])}
            D1[131] = D1[125](table.unpack(D1[133]))
            D1[125] = _U.fn47
            D1[133] = _U.fn36
            D1[140] = 245012+1235966
            D1[139] = D1[140]- -722685
            D1[137] = -473011+D1[139]
            D1[135] = 304603323%D1[137]
            D1[134] = {D1[133](D1[135])}
            D1[132] = D1[125](table.unpack(D1[134]))
            D1[133] = _U.u_D130
            D1[134] = _U.fn47
            D1[136] = _U.fn36
            D1[141] = 86190+-839191
            D1[144] = 129312+-496567
            D1[142] = 275860+D1[144]
            D1[140] = D1[141]-D1[142]
            D1[138] = -652942-D1[140]
            D1[137] = {D1[136](D1[138])}
            D1[135] = D1[134](table.unpack(D1[137]))
            D1[125] = D1[133][D1[135]]
            D1[133] = _U.fn47
            D1[135] = _U.fn36
            D1[139] = 184533+529864
            D1[137] = 722949-D1[139]
            D1[136] = {D1[135](D1[137])}
            D1[121] = D1[112].Toggle
            D1[134] = D1[133](table.unpack(D1[136]))
            D1[133] = _F.fn_118
            D1[124] = {[D1[126]]=D1[127],[D1[128]]=D1[129],[D1[130]]=D1[131];[D1[132]]=D1[125];[D1[134]]=D1[133]}
            D1[121] = D1[121](D1[112],D1[124])
            D1[125] = _U.fn47
            D1[127] = _U.fn36
            D1[130] = 689666836- -869033
            D1[131] = 3303869-426672
            D1[129] = D1[130]%D1[131]
            D1[128] = {D1[127](D1[129])}
            D1[126] = D1[125](table.unpack(D1[128]))
            D1[125] = _U.fn47
            D1[128] = _U.fn36
            D1[130] = 260453-252013
            D1[129] = {D1[128](D1[130])}
            D1[127] = D1[125](table.unpack(D1[129]))
            D1[125] = _U.fn47
            D1[129] = _U.fn36
            D1[133] = -1156661- -1037723
            D1[131] = -110059-D1[133]
            D1[130] = {D1[129](D1[131])}
            D1[128] = D1[125](table.unpack(D1[130]))
            D1[125] = _U.fn47
            D1[130] = _U.fn36
            D1[132] = 470844-462407
            D1[131] = {D1[130](D1[132])}
            D1[129] = D1[125](table.unpack(D1[131]))
            D1[125] = _U.fn47
            D1[131] = _U.fn36
            D1[137] = -877457- -682984
            D1[136] = D1[137]+-7216
            D1[135] = D1[136]- -11239
            D1[133] = -181577-D1[135]
            D1[132] = {D1[131](D1[133])}
            D1[130] = D1[125](table.unpack(D1[132]))
            D1[125] = _U.fn47
            D1[132] = _U.fn36
            D1[136] = 975876-572789
            D1[135] = D1[136]+-1349771
            D1[136] = -152321+-802897
            D1[134] = D1[135]-D1[136]
            D1[133] = {D1[132](D1[134])}
            D1[131] = D1[125](table.unpack(D1[133]))
            D1[125] = _U.fn47
            D1[133] = _U.fn36
            D1[135] = 221505-212934
            D1[134] = {D1[133](D1[135])}
            D1[132] = D1[125](table.unpack(D1[134]))
            D1[133] = _U.u_D130
            D1[134] = _U.fn47
            D1[136] = _U.fn36
            D1[140] = -740132- -731691
            D1[138] = 93-D1[140]
            D1[137] = {D1[136](D1[138])}
            D1[135] = D1[134](table.unpack(D1[137]))
            D1[125] = D1[133][D1[135]]
            D1[133] = _U.fn47
            D1[135] = _U.fn36
            D1[137] = -266219- -274771
            D1[136] = {D1[135](D1[137])}
            D1[134] = D1[133](table.unpack(D1[136]))
            D1[133] = _F.fn_119
            D1[121] = D1[112].Toggle
            D1[124] = {[D1[126]]=D1[127],[D1[128]]=D1[129];[D1[130]]=D1[131],[D1[132]]=D1[125],[D1[134]]=D1[133]}
            D1[121] = D1[121](D1[112],D1[124])
            D1[125] = _U.fn47
            D1[127] = _U.fn36
            D1[131] = -525987+350865276640
            D1[130] = D1[131]%3279180596
            D1[129] = D1[130]%13191931
            D1[128] = {D1[127](D1[129])}
            D1[126] = D1[125](table.unpack(D1[128]))
            D1[125] = _U.fn47
            D1[128] = _U.fn36
            D1[132] = -445753+-128298
            D1[133] = -724145+110727
            D1[131] = D1[132]-D1[133]
            D1[132] = -231153+261840
            D1[130] = D1[131]-D1[132]
            D1[129] = {D1[128](D1[130])}
            D1[127] = D1[125](table.unpack(D1[129]))
            D1[125] = _U.fn47
            D1[129] = _U.fn36
            D1[131] = 10325099%3438740
            D1[130] = {D1[129](D1[131])}
            D1[128] = D1[125](table.unpack(D1[130]))
            D1[125] = _U.fn47
            D1[130] = _U.fn36
            D1[135] = 70953428769%296919127
            D1[133] = -762952+D1[135]
            D1[132] = D1[133]%11912703
            D1[131] = {D1[130](D1[132])}
            D1[129] = D1[125](table.unpack(D1[131]))
            D1[125] = _U.fn47
            D1[131] = _U.fn36
            D1[135] = -169890-461629
            D1[133] = 640392+D1[135]
            D1[132] = {D1[131](D1[133])}
            D1[130] = D1[125](table.unpack(D1[132]))
            D1[125] = _U.fn47
            D1[132] = _U.fn36
            D1[135] = 679739+249489279
            D1[138] = 4466740187-1028708
            D1[141] = -120126- -265157
            D1[139] = -851373-D1[141]
            D1[137] = D1[138]-D1[139]
            D1[136] = D1[137]%17757316
            D1[134] = D1[135]%D1[136]
            D1[133] = {D1[132](D1[134])}
            D1[131] = D1[125](table.unpack(D1[133]))
            D1[125] = _U.fn47
            D1[133] = _U.fn36
            D1[135] = 525414324%3146143
            D1[134] = {D1[133](D1[135])}
            D1[132] = D1[125](table.unpack(D1[134]))
            D1[134] = -52233+-928389
            D1[135] = 2897334146-710682
            D1[133] = D1[134]+D1[135]
            D1[125] = D1[133]%11490646
            D1[133] = _U.fn47
            D1[135] = _U.fn36
            D1[140] = 851075+211908152
            D1[139] = D1[140]%9220476
            D1[137] = 154871346%D1[139]
            D1[136] = {D1[135](D1[137])}
            D1[134] = D1[133](table.unpack(D1[136]))
            D1[135] = _U.fn47
            D1[137] = _U.fn36
            D1[139] = 1361405887%14035027
            D1[138] = {D1[137](D1[139])}
            D1[136] = D1[135](table.unpack(D1[138]))
            D1[138] = -222831+-619774
            D1[135] = -842605-D1[138]
            D1[137] = _U.fn47
            D1[139] = _U.fn36
            D1[141] = -355304+364174
            D1[140] = {D1[139](D1[141])}
            D1[138] = D1[137](table.unpack(D1[140]))
            D1[137] = -180816- -186816
            D1[139] = _U.fn47
            D1[141] = _U.fn36
            D1[143] = 497612+-488914
            D1[142] = {D1[141](D1[143])}
            D1[140] = D1[139](table.unpack(D1[142]))
            D1[141] = _U.u_D130
            D1[142] = _U.fn47
            D1[144] = _U.fn36
            D1[146] = 42071318%14021014
            D1[145] = {D1[144](D1[146])}
            D1[143] = D1[142](table.unpack(D1[145]))
            D1[139] = D1[141][D1[143]]
            D1[133] = {[D1[136]]=D1[135];[D1[138]]=D1[137],[D1[140]]=D1[139]}
            D1[135] = _U.fn47
            D1[137] = _U.fn36
            D1[139] = -547993- -556545
            D1[138] = {D1[137](D1[139])}
            D1[136] = D1[135](table.unpack(D1[138]))
            D1[121] = D1[112].Slider
            D1[135] = _F.fn_120
            D1[124] = {[D1[126]]=D1[127];[D1[128]]=D1[129],[D1[130]]=D1[131],[D1[132]]=D1[125];[D1[134]]=D1[133];[D1[136]]=D1[135]}
            D1[121] = D1[121](D1[112],D1[124])
            D1[125] = _U.fn47
            D1[127] = _U.fn36
            D1[134] = 298965242994%1340665807
            D1[133] = D1[134]%6487612
            D1[134] = -1023452+-486654
            D1[132] = D1[133]+D1[134]
            D1[130] = -627721-D1[132]
            D1[129] = D1[130]- -111972
            D1[128] = {D1[127](D1[129])}
            D1[126] = D1[125](table.unpack(D1[128]))
            D1[125] = _U.fn47
            D1[128] = _U.fn36
            D1[137] = 822204366%4487891
            D1[135] = 1203695-D1[137]
            D1[134] = D1[135]+-1899360
            D1[132] = 972005+D1[134]
            D1[130] = 652466+D1[132]
            D1[129] = {D1[128](D1[130])}
            D1[127] = D1[125](table.unpack(D1[129]))
            D1[125] = _U.fn47
            D1[129] = _U.fn36
            D1[131] = -113901- -122780
            D1[130] = {D1[129](D1[131])}
            D1[128] = D1[125](table.unpack(D1[130]))
            D1[125] = _U.fn47
            D1[130] = _U.fn36
            D1[133] = 981971-810408
            D1[132] = D1[133]-162931
            D1[131] = {D1[130](D1[132])}
            D1[129] = D1[125](table.unpack(D1[131]))
            D1[125] = _U.fn47
            D1[131] = _U.fn36
            D1[147] = -44194+-171243
            D1[145] = -337481+D1[147]
            D1[143] = 655252+D1[145]
            D1[141] = 300546-D1[143]
            D1[140] = D1[141]- -793628
            D1[139] = D1[140]+-912412
            D1[137] = -546526+D1[139]
            D1[138] = 658524-322545
            D1[136] = D1[137]-D1[138]
            D1[135] = D1[136]- -997068
            D1[133] = -185703+D1[135]
            D1[132] = {D1[131](D1[133])}
            D1[130] = D1[125](table.unpack(D1[132]))
            D1[125] = _U.fn47
            D1[132] = _U.fn36
            D1[134] = 101588543%1493826
            D1[133] = {D1[132](D1[134])}
            D1[131] = D1[125](table.unpack(D1[133]))
            D1[121] = D1[112].Paragraph
            D1[124] = {[D1[126]]=D1[127],[D1[128]]=D1[129];[D1[130]]=D1[131]}
            D1[121] = D1[121](D1[112],D1[124])
            D1[124] = A()
            _U.u_D1124 = D1[121]
            D1[126] = _U.fn47
            D1[128] = _U.fn36
            D1[135] = -576080- -935201
            D1[134] = D1[135]+-380407
            D1[132] = -8820-D1[134]
            D1[131] = D1[132]- -231399
            D1[132] = -1114056- -878780
            D1[130] = D1[131]+D1[132]
            D1[129] = {D1[128](D1[130])}
            D1[127] = D1[126](table.unpack(D1[129]))
            D1[126] = _U.fn47
            D1[129] = _U.fn36
            D1[131] = 860045+-851724
            D1[130] = {D1[129](D1[131])}
            D1[128] = D1[126](table.unpack(D1[130]))
            D1[126] = _U.fn47
            D1[130] = _U.fn36
            D1[132] = -224070- -232949
            D1[131] = {D1[130](D1[132])}
            D1[129] = D1[126](table.unpack(D1[131]))
            D1[126] = _U.fn47
            D1[131] = _U.fn36
            D1[134] = 911948+-169826
            D1[133] = D1[134]+-733658
            D1[132] = {D1[131](D1[133])}
            D1[130] = D1[126](table.unpack(D1[132]))
            D1[126] = _U.fn47
            D1[132] = _U.fn36
            D1[139] = 996923092-1004471
            D1[138] = D1[139]-552591
            D1[137] = D1[138]- -56722
            D1[135] = -983644+D1[137]
            D1[134] = D1[135]%5586690
            D1[133] = {D1[132](D1[134])}
            D1[131] = D1[126](table.unpack(D1[133]))
            D1[126] = _U.fn47
            D1[133] = _U.fn36
            D1[141] = -267733-397328
            D1[140] = D1[141]+1125275590
            D1[142] = 325620+529222
            D1[141] = D1[142]+14744125
            D1[139] = D1[140]%D1[141]
            D1[137] = -753108+D1[139]
            D1[136] = D1[137]+-1161409
            D1[139] = -502910-328368
            D1[137] = 393023+D1[139]
            D1[135] = D1[136]-D1[137]
            D1[134] = {D1[133](D1[135])}
            D1[132] = D1[126](table.unpack(D1[134]))
            D1[125] = {[D1[127]]=D1[128],[D1[129]]=D1[130];[D1[131]]=D1[132]}
            D1[121] = D1[113].Paragraph
            D1[121] = D1[121](D1[113],D1[125])
            D1[121] = D1[113].Divider
            D1[121] = D1[121](D1[113])
            D1[126] = _U.fn47
            D1[128] = _U.fn36
            D1[132] = -147491- -700768
            D1[130] = 561866-D1[132]
            D1[129] = {D1[128](D1[130])}
            D1[127] = D1[126](table.unpack(D1[129]))
            D1[126] = _U.fn47
            D1[129] = _U.fn36
            D1[132] = 454251020%4730860
            D1[133] = -257635+337670
            D1[131] = D1[132]-D1[133]
            D1[130] = {D1[129](D1[131])}
            D1[128] = D1[126](table.unpack(D1[130]))
            D1[126] = _U.fn47
            D1[130] = _U.fn36
            D1[135] = 48464657%733396
            D1[133] = -5922-D1[135]
            D1[132] = D1[133]- -74886
            D1[131] = {D1[130](D1[132])}
            D1[129] = D1[126](table.unpack(D1[131]))
            D1[130] = -1026437+817665
            D1[126] = D1[130]+208773
            D1[130] = _U.fn47
            D1[132] = _U.fn36
            D1[138] = -719604-263781
            D1[136] = 83258+D1[138]
            D1[134] = 908698+D1[136]
            D1[133] = {D1[132](D1[134])}
            D1[131] = D1[130](table.unpack(D1[133]))
            D1[132] = _U.fn47
            D1[134] = _U.fn36
            D1[136] = -955380+963648
            D1[135] = {D1[134](D1[136])}
            D1[133] = D1[132](table.unpack(D1[135]))
            D1[132] = -598886- -598902
            D1[134] = _U.fn47
            D1[136] = _U.fn36
            D1[138] = 301291+-292421
            D1[137] = {D1[136](D1[138])}
            D1[135] = D1[134](table.unpack(D1[137]))
            D1[137] = 3065583518%18390757
            D1[134] = 2658032104%D1[137]
            D1[136] = _U.fn47
            D1[138] = _U.fn36
            D1[142] = 961088-747680
            D1[143] = -874286+-242044
            D1[141] = D1[142]+D1[143]
            D1[140] = D1[141]- -911620
            D1[139] = {D1[138](D1[140])}
            D1[137] = D1[136](table.unpack(D1[139]))
            D1[138] = _U.u_D131
            D1[139] = _U.fn47
            D1[141] = _U.fn36
            D1[143] = 2896678291%16552397
            D1[142] = {D1[141](D1[143])}
            D1[140] = D1[139](table.unpack(D1[142]))
            D1[136] = D1[138][D1[140]]
            D1[130] = {[D1[133]]=D1[132],[D1[135]]=D1[134],[D1[137]]=D1[136]}
            D1[132] = _U.fn47
            D1[134] = _U.fn36
            D1[136] = -836996+845869
            D1[135] = {D1[134](D1[136])}
            D1[133] = D1[132](table.unpack(D1[135]))
            D1[132] = _U.fn47
            D1[135] = _U.fn36
            D1[137] = 335837168%1930048
            D1[136] = {D1[135](D1[137])}
            D1[134] = D1[132](table.unpack(D1[136]))
            D1[132] = _U.fn47
            D1[136] = _U.fn36
            D1[138] = 577577+-569025
            D1[137] = {D1[136](D1[138])}
            D1[135] = D1[132](table.unpack(D1[137]))
            D1[132] = _F.fn_121
            D1[125] = {[D1[127]]=D1[128],[D1[129]]=D1[126],[D1[131]]=D1[130];[D1[133]]=D1[134];[D1[135]]=D1[132]}
            D1[121] = D1[113].Slider
            D1[121] = D1[121](D1[113],D1[125])
            D1[126] = _U.fn47
            D1[128] = _U.fn36
            D1[130] = 1070834339%11271850
            D1[129] = {D1[128](D1[130])}
            D1[127] = D1[126](table.unpack(D1[129]))
            D1[126] = _U.fn47
            D1[129] = _U.fn36
            D1[131] = -195974- -204792
            D1[130] = {D1[129](D1[131])}
            D1[128] = D1[126](table.unpack(D1[130]))
            D1[126] = _U.fn47
            D1[130] = _U.fn36
            D1[132] = 334403543%13375804
            D1[131] = {D1[130](D1[132])}
            D1[129] = D1[126](table.unpack(D1[131]))
            D1[126] = 373747-373746
            D1[130] = _U.fn47
            D1[132] = _U.fn36
            D1[135] = -355615-684571
            D1[136] = 1198622-149865
            D1[134] = D1[135]+D1[136]
            D1[133] = {D1[132](D1[134])}
            D1[131] = D1[130](table.unpack(D1[133]))
            D1[132] = _U.fn47
            D1[134] = _U.fn36
            D1[140] = 15101295-36916
            D1[138] = 196138133%D1[140]
            D1[136] = 309474-D1[138]
            D1[135] = {D1[134](D1[136])}
            D1[133] = D1[132](table.unpack(D1[135]))
            D1[132] = 859788-859738
            D1[134] = _U.fn47
            D1[136] = _U.fn36
            D1[142] = -70493- -687959
            D1[145] = 789516+-1581427
            D1[143] = -2042620-D1[145]
            D1[141] = D1[142]+D1[143]
            D1[140] = D1[141]- -58946
            D1[138] = 583167+D1[140]
            D1[137] = {D1[136](D1[138])}
            D1[135] = D1[134](table.unpack(D1[137]))
            D1[137] = -331729-151955
            D1[134] = 483884+D1[137]
            D1[136] = _U.fn47
            D1[138] = _U.fn36
            D1[145] = -73821+-1696159
            D1[144] = D1[145]- -985745
            D1[142] = -1143721-D1[144]
            D1[141] = D1[142]-545705
            D1[140] = D1[141]+913889
            D1[139] = {D1[138](D1[140])}
            D1[137] = D1[136](table.unpack(D1[139]))
            D1[138] = _U.u_D131
            D1[139] = _U.fn47
            D1[141] = _U.fn36
            D1[146] = 617047915300%3353555314
            D1[145] = D1[146]%27100816
            D1[143] = 1931061824%D1[145]
            D1[142] = {D1[141](D1[143])}
            D1[140] = D1[139](table.unpack(D1[142]))
            D1[136] = D1[138][D1[140]]
            D1[130] = {[D1[133]]=D1[132];[D1[135]]=D1[134],[D1[137]]=D1[136]}
            D1[132] = _U.fn47
            D1[134] = _U.fn36
            D1[136] = -757613+766486
            D1[135] = {D1[134](D1[136])}
            D1[133] = D1[132](table.unpack(D1[135]))
            D1[132] = _U.fn47
            D1[135] = _U.fn36
            D1[137] = -1000574- -1009068
            D1[136] = {D1[135](D1[137])}
            D1[134] = D1[132](table.unpack(D1[136]))
            D1[132] = _U.fn47
            D1[136] = _U.fn36
            D1[138] = -1001661+1010213
            D1[137] = {D1[136](D1[138])}
            D1[135] = D1[132](table.unpack(D1[137]))
            D1[132] = _F.fn_122
            D1[125] = {[D1[127]]=D1[128],[D1[129]]=D1[126];[D1[131]]=D1[130];[D1[133]]=D1[134];[D1[135]]=D1[132]}
            D1[121] = D1[113].Slider
            D1[121] = D1[121](D1[113],D1[125])
            D1[126] = _U.fn47
            D1[128] = _U.fn36
            D1[130] = 208146813%9911344
            D1[129] = {D1[128](D1[130])}
            D1[127] = D1[126](table.unpack(D1[129]))
            D1[126] = _U.fn47
            D1[129] = _U.fn36
            D1[131] = 1048299+-1039526
            D1[130] = {D1[129](D1[131])}
            D1[128] = D1[126](table.unpack(D1[130]))
            D1[126] = _U.fn47
            D1[130] = _U.fn36
            D1[136] = 643199+9828190223
            D1[134] = -519377+D1[136]
            D1[133] = D1[134]%491941854
            D1[132] = D1[133]%2188227
            D1[131] = {D1[130](D1[132])}
            D1[129] = D1[126](table.unpack(D1[131]))
            D1[126] = _U.fn47
            D1[131] = _U.fn36
            D1[133] = 2428436900%16189523
            D1[132] = {D1[131](D1[133])}
            D1[130] = D1[126](table.unpack(D1[132]))
            D1[126] = _U.fn47
            D1[132] = _U.fn36
            D1[134] = 1312673153%5707236
            D1[133] = {D1[132](D1[134])}
            D1[131] = D1[126](table.unpack(D1[133]))
            D1[126] = _U.fn47
            D1[133] = _U.fn36
            D1[135] = -1947- -10246
            D1[134] = {D1[133](D1[135])}
            D1[132] = D1[126](table.unpack(D1[134]))
            D1[126] = _U.fn47
            D1[134] = _U.fn36
            D1[136] = 1890287247%8078114
            D1[135] = {D1[134](D1[136])}
            D1[133] = D1[126](table.unpack(D1[135]))
            D1[134] = _U.u_D131
            D1[135] = _U.fn47
            D1[137] = _U.fn36
            D1[139] = 328516579%8212707
            D1[138] = {D1[137](D1[139])}
            D1[136] = D1[135](table.unpack(D1[138]))
            D1[126] = D1[134][D1[136]]
            D1[134] = _U.fn47
            D1[136] = _U.fn36
            D1[138] = 2118307300%11703308
            D1[121] = D1[113].Toggle
            D1[137] = {D1[136](D1[138])}
            D1[135] = D1[134](table.unpack(D1[137]))
            D1[134] = _F.fn_123
            D1[125] = {[D1[127]]=D1[128],[D1[129]]=D1[130],[D1[131]]=D1[132],[D1[133]]=D1[126],[D1[135]]=D1[134]}
            D1[121] = D1[121](D1[113],D1[125])
            D1[126] = _U.fn47
            D1[128] = _U.fn36
            D1[130] = 474835+-466246
            D1[129] = {D1[128](D1[130])}
            D1[127] = D1[126](table.unpack(D1[129]))
            D1[126] = _U.fn47
            D1[129] = _U.fn36
            D1[132] = 2771262195%77105892
            D1[131] = D1[132]%2686950
            D1[130] = {D1[129](D1[131])}
            D1[128] = D1[126](table.unpack(D1[130]))
            D1[126] = _U.fn47
            D1[130] = _U.fn36
            D1[134] = 1164852-176335
            D1[132] = 996960-D1[134]
            D1[131] = {D1[130](D1[132])}
            D1[129] = D1[126](table.unpack(D1[131]))
            D1[126] = 570859569%3480851
            D1[130] = _U.fn47
            D1[132] = _U.fn36
            D1[134] = 252808-244237
            D1[133] = {D1[132](D1[134])}
            D1[131] = D1[130](table.unpack(D1[133]))
            D1[132] = _U.fn47
            D1[134] = _U.fn36
            D1[136] = -56431+64699
            D1[135] = {D1[134](D1[136])}
            D1[133] = D1[132](table.unpack(D1[135]))
            D1[132] = -713567+713577
            D1[134] = _U.fn47
            D1[136] = _U.fn36
            D1[138] = -629653+638523
            D1[137] = {D1[136](D1[138])}
            D1[135] = D1[134](table.unpack(D1[137]))
            D1[138] = 606102+-1276446
            D1[136] = 919454990-D1[138]
            D1[140] = 364489+1286390431
            D1[138] = -462981+D1[140]
            D1[139] = -972557+15344506
            D1[137] = D1[138]%D1[139]
            D1[134] = D1[136]%D1[137]
            D1[136] = _U.fn47
            D1[138] = _U.fn36
            D1[144] = 697424-231718
            D1[142] = -384818+D1[144]
            D1[140] = -72190+D1[142]
            D1[139] = {D1[138](D1[140])}
            D1[137] = D1[136](table.unpack(D1[139]))
            D1[138] = _U.u_D131
            D1[139] = _U.fn47
            D1[141] = _U.fn36
            D1[143] = 2203895976%11130745
            D1[142] = {D1[141](D1[143])}
            D1[140] = D1[139](table.unpack(D1[142]))
            D1[136] = D1[138][D1[140]]
            D1[130] = {[D1[133]]=D1[132],[D1[135]]=D1[134];[D1[137]]=D1[136]}
            D1[132] = _U.fn47
            D1[134] = _U.fn36
            D1[136] = 2829277973%13472710
            D1[135] = {D1[134](D1[136])}
            D1[133] = D1[132](table.unpack(D1[135]))
            D1[132] = _U.fn47
            D1[135] = _U.fn36
            D1[138] = 633710256- -66066
            D1[137] = D1[138]%2907192
            D1[136] = {D1[135](D1[137])}
            D1[134] = D1[132](table.unpack(D1[136]))
            D1[132] = _U.fn47
            D1[136] = _U.fn36
            D1[138] = 912088-903536
            D1[137] = {D1[136](D1[138])}
            D1[135] = D1[132](table.unpack(D1[137]))
            D1[121] = D1[113].Slider
            D1[132] = _F.fn_124
            D1[125] = {[D1[127]]=D1[128];[D1[129]]=D1[126];[D1[131]]=D1[130];[D1[133]]=D1[134],[D1[135]]=D1[132]}
            D1[121] = D1[121](D1[113],D1[125])
            D1[126] = _U.fn47
            D1[128] = _U.fn36
            D1[130] = 219991+-211402
            D1[129] = {D1[128](D1[130])}
            D1[127] = D1[126](table.unpack(D1[129]))
            D1[126] = _U.fn47
            D1[129] = _U.fn36
            D1[131] = 17566779%146321
            D1[130] = {D1[129](D1[131])}
            D1[128] = D1[126](table.unpack(D1[130]))
            D1[126] = _U.fn47
            D1[130] = _U.fn36
            D1[132] = 677841-668968
            D1[131] = {D1[130](D1[132])}
            D1[129] = D1[126](table.unpack(D1[131]))
            D1[126] = _U.fn47
            D1[131] = _U.fn36
            D1[133] = 915028008%5140559
            D1[132] = {D1[131](D1[133])}
            D1[130] = D1[126](table.unpack(D1[132]))
            D1[126] = _U.fn47
            D1[132] = _U.fn36
            D1[134] = -66915+75486
            D1[133] = {D1[132](D1[134])}
            D1[131] = D1[126](table.unpack(D1[133]))
            D1[132] = _U.u_D131
            D1[133] = _U.fn47
            D1[135] = _U.fn36
            D1[137] = -1029118- -1037624
            D1[136] = {D1[135](D1[137])}
            D1[134] = D1[133](table.unpack(D1[136]))
            D1[126] = D1[132][D1[134]]
            D1[132] = _U.fn47
            D1[134] = _U.fn36
            D1[137] = 1886083-841471
            D1[136] = D1[137]+-1036060
            D1[135] = {D1[134](D1[136])}
            D1[133] = D1[132](table.unpack(D1[135]))
            D1[132] = _F.fn_125
            D1[121] = D1[113].Toggle
            D1[125] = {[D1[127]]=D1[128],[D1[129]]=D1[130],[D1[131]]=D1[126],[D1[133]]=D1[132]}
            D1[121] = D1[121](D1[113],D1[125])
            D1[126] = _U.fn47
            D1[128] = _U.fn36
            D1[132] = 134626-277796
            D1[130] = -134581-D1[132]
            D1[129] = {D1[128](D1[130])}
            D1[127] = D1[126](table.unpack(D1[129]))
            D1[126] = _U.fn47
            D1[129] = _U.fn36
            D1[133] = -662952-291679
            D1[131] = 963042+D1[133]
            D1[130] = {D1[129](D1[131])}
            D1[128] = D1[126](table.unpack(D1[130]))
            D1[126] = _U.fn47
            D1[130] = _U.fn36
            D1[133] = -706997- -1035686
            D1[132] = D1[133]-319816
            D1[131] = {D1[130](D1[132])}
            D1[129] = D1[126](table.unpack(D1[131]))
            D1[126] = _U.fn47
            D1[131] = _U.fn36
            D1[133] = -759378- -767999
            D1[132] = {D1[131](D1[133])}
            D1[130] = D1[126](table.unpack(D1[132]))
            D1[126] = _U.fn47
            D1[132] = _U.fn36
            D1[135] = -906239- -141671
            D1[134] = D1[135]+773139
            D1[133] = {D1[132](D1[134])}
            D1[131] = D1[126](table.unpack(D1[133]))
            D1[132] = _U.u_D131
            D1[133] = _U.fn47
            D1[135] = _U.fn36
            D1[137] = 226750682%10797241
            D1[136] = {D1[135](D1[137])}
            D1[134] = D1[133](table.unpack(D1[136]))
            D1[126] = D1[132][D1[134]]
            D1[132] = _U.fn47
            D1[134] = _U.fn36
            D1[136] = 1036108+-1027556
            D1[135] = {D1[134](D1[136])}
            D1[133] = D1[132](table.unpack(D1[135]))
            D1[132] = _F.fn_126
            D1[125] = {[D1[127]]=D1[128],[D1[129]]=D1[130];[D1[131]]=D1[126],[D1[133]]=D1[132]}
            D1[121] = D1[113].Toggle
            D1[121] = D1[121](D1[113],D1[125])
            D1[121] = D1[113].Divider
            D1[121] = D1[121](D1[113])
            D1[126] = _U.fn47
            D1[128] = _U.fn36
            D1[130] = -380839+389428
            D1[129] = {D1[128](D1[130])}
            D1[127] = D1[126](table.unpack(D1[129]))
            D1[126] = _U.fn47
            D1[129] = _U.fn36
            D1[132] = -52755-308289
            D1[131] = D1[132]+369743
            D1[130] = {D1[129](D1[131])}
            D1[128] = D1[126](table.unpack(D1[130]))
            D1[126] = _U.fn47
            D1[130] = _U.fn36
            D1[132] = 804633823%4257277
            D1[131] = {D1[130](D1[132])}
            D1[129] = D1[126](table.unpack(D1[131]))
            D1[126] = _U.fn47
            D1[131] = _U.fn36
            D1[133] = 329510+-320785
            D1[132] = {D1[131](D1[133])}
            D1[130] = D1[126](table.unpack(D1[132]))
            D1[126] = _U.fn47
            D1[132] = _U.fn36
            D1[141] = -139569- -121224
            D1[144] = 2187271497%10881415
            D1[142] = -483244+D1[144]
            D1[140] = D1[141]-D1[142]
            D1[138] = -678931+D1[140]
            D1[136] = 109409-D1[138]
            D1[134] = 439075-D1[136]
            D1[133] = {D1[132](D1[134])}
            D1[131] = D1[126](table.unpack(D1[133]))
            D1[126] = _F.fn_127
            D1[125] = {[D1[127]]=D1[128];[D1[129]]=D1[130],[D1[131]]=D1[126]}
            D1[121] = D1[113].Button
            D1[121] = D1[121](D1[113],D1[125])
            D1[126] = _U.fn47
            D1[128] = _U.fn36
            D1[130] = -184747+193336
            D1[129] = {D1[128](D1[130])}
            D1[127] = D1[126](table.unpack(D1[129]))
            D1[126] = _U.fn47
            D1[129] = _U.fn36
            D1[131] = -612643- -621052
            D1[130] = {D1[129](D1[131])}
            D1[128] = D1[126](table.unpack(D1[130]))
            D1[126] = _U.fn47
            D1[130] = _U.fn36
            D1[132] = -736059+744529
            D1[131] = {D1[130](D1[132])}
            D1[129] = D1[126](table.unpack(D1[131]))
            D1[126] = _U.fn47
            D1[131] = _U.fn36
            D1[133] = 387111+-378644
            D1[132] = {D1[131](D1[133])}
            D1[130] = D1[126](table.unpack(D1[132]))
            D1[126] = _U.fn47
            D1[132] = _U.fn36
            D1[134] = 426027+-417475
            D1[133] = {D1[132](D1[134])}
            D1[131] = D1[126](table.unpack(D1[133]))
            D1[121] = D1[113].Button
            D1[126] = _F.fn_128
            D1[125] = {[D1[127]]=D1[128],[D1[129]]=D1[130],[D1[131]]=D1[126]}
            D1[121] = D1[121](D1[113],D1[125])
            D1[126] = _U.fn47
            D1[128] = _U.fn36
            D1[130] = 1989762928%15667357
            D1[129] = {D1[128](D1[130])}
            D1[127] = D1[126](table.unpack(D1[129]))
            D1[126] = _U.fn47
            D1[129] = _U.fn36
            D1[133] = 1027453+-49806
            D1[131] = -968835+D1[133]
            D1[130] = {D1[129](D1[131])}
            D1[128] = D1[126](table.unpack(D1[130]))
            D1[126] = _U.fn47
            D1[130] = _U.fn36
            D1[138] = -959233- -839758
            D1[136] = -529984-D1[138]
            D1[134] = 5285001-D1[136]
            D1[132] = 757511300%D1[134]
            D1[131] = {D1[130](D1[132])}
            D1[129] = D1[126](table.unpack(D1[131]))
            D1[126] = _U.fn47
            D1[131] = _U.fn36
            D1[133] = 481929-473431
            D1[132] = {D1[131](D1[133])}
            D1[130] = D1[126](table.unpack(D1[132]))
            D1[126] = _U.fn47
            D1[132] = _U.fn36
            D1[134] = 583919+-575367
            D1[121] = D1[113].Button
            D1[133] = {D1[132](D1[134])}
            D1[131] = D1[126](table.unpack(D1[133]))
            D1[126] = _F.copyToClipboard_2
            D1[125] = {[D1[127]]=D1[128],[D1[129]]=D1[130];[D1[131]]=D1[126]}
            D1[121] = D1[121](D1[113],D1[125])
            D1[126] = _U.fn47
            D1[128] = _U.fn36
            D1[130] = 84922+-76333
            D1[129] = {D1[128](D1[130])}
            D1[127] = D1[126](table.unpack(D1[129]))
            D1[126] = _U.fn47
            D1[129] = _U.fn36
            D1[131] = 112564+-103762
            D1[130] = {D1[129](D1[131])}
            D1[128] = D1[126](table.unpack(D1[130]))
            D1[126] = _U.fn47
            D1[130] = _U.fn36
            D1[134] = 2349706458%15225837
            D1[132] = 295662479%D1[134]
            D1[131] = {D1[130](D1[132])}
            D1[129] = D1[126](table.unpack(D1[131]))
            D1[126] = _U.fn47
            D1[131] = _U.fn36
            D1[135] = -1103593- -513876
            D1[133] = -580908-D1[135]
            D1[132] = {D1[131](D1[133])}
            D1[130] = D1[126](table.unpack(D1[132]))
            D1[126] = _U.fn47
            D1[132] = _U.fn36
            D1[136] = 386396+-178731
            D1[134] = -199377+D1[136]
            D1[133] = {D1[132](D1[134])}
            D1[131] = D1[126](table.unpack(D1[133]))
            D1[126] = _U.fn47
            D1[133] = _U.fn36
            D1[135] = 90002-81712
            D1[134] = {D1[133](D1[135])}
            D1[132] = D1[126](table.unpack(D1[134]))
            D1[125] = {[D1[127]]=D1[128],[D1[129]]=D1[130],[D1[131]]=D1[132]}
            D1[121] = D1[114].Paragraph
            D1[121] = D1[121](D1[114],D1[125])
            D1[121] = D1[114].Divider
            D1[121] = D1[121](D1[114])
            D1[126] = _U.fn47
            D1[128] = _U.fn36
            D1[135] = 507849+-141176
            D1[133] = 1555985-D1[135]
            D1[131] = -234412+D1[133]
            D1[130] = D1[131]-946311
            D1[129] = {D1[128](D1[130])}
            D1[127] = D1[126](table.unpack(D1[129]))
            D1[126] = _U.fn47
            D1[129] = _U.fn36
            D1[131] = 519575-511325
            D1[130] = {D1[129](D1[131])}
            D1[128] = D1[126](table.unpack(D1[130]))
            D1[126] = _U.fn47
            D1[130] = _U.fn36
            D1[132] = -999538+1008411
            D1[131] = {D1[130](D1[132])}
            D1[129] = D1[126](table.unpack(D1[131]))
            D1[126] = _U.fn47
            D1[131] = _U.fn36
            D1[137] = 439416911%11635651
            D1[135] = 588283185%D1[137]
            D1[133] = -1018000+D1[135]
            D1[132] = {D1[131](D1[133])}
            D1[130] = D1[126](table.unpack(D1[132]))
            D1[126] = _U.fn47
            D1[132] = _U.fn36
            D1[136] = 800210-1002796
            D1[134] = -194015-D1[136]
            D1[133] = {D1[132](D1[134])}
            D1[131] = D1[126](table.unpack(D1[133]))
            D1[132] = _U.u_D131
            D1[133] = _U.fn47
            D1[135] = _U.fn36
            D1[139] = -11303- -483650
            D1[137] = 481148-D1[139]
            D1[136] = {D1[135](D1[137])}
            D1[134] = D1[133](table.unpack(D1[136]))
            D1[126] = D1[132][D1[134]]
            D1[132] = _U.fn47
            D1[134] = _U.fn36
            D1[137] = -1032119+1323104
            D1[136] = D1[137]+-282433
            D1[135] = {D1[134](D1[136])}
            D1[133] = D1[132](table.unpack(D1[135]))
            D1[132] = _F.fn_130
            D1[125] = {[D1[127]]=D1[128];[D1[129]]=D1[130],[D1[131]]=D1[126];[D1[133]]=D1[132]}
            D1[121] = D1[114].Toggle
            D1[121] = D1[121](D1[114],D1[125])
            D1[126] = _U.fn47
            D1[128] = _U.fn36
            D1[132] = 219036+-67788
            D1[130] = 9688461%D1[132]
            D1[129] = {D1[128](D1[130])}
            D1[127] = D1[126](table.unpack(D1[129]))
            D1[126] = _U.fn47
            D1[129] = _U.fn36
            D1[132] = -798435+420423
            D1[131] = D1[132]- -386757
            D1[130] = {D1[129](D1[131])}
            D1[128] = D1[126](table.unpack(D1[130]))
            D1[126] = _U.fn47
            D1[130] = _U.fn36
            D1[132] = 1527666919%14277178
            D1[131] = {D1[130](D1[132])}
            D1[129] = D1[126](table.unpack(D1[131]))
            D1[126] = _U.fn47
            D1[131] = _U.fn36
            D1[133] = -447056+455427
            D1[132] = {D1[131](D1[133])}
            D1[130] = D1[126](table.unpack(D1[132]))
            D1[126] = _U.fn47
            D1[132] = _U.fn36
            D1[135] = 347812+-1045914
            D1[134] = D1[135]- -706673
            D1[133] = {D1[132](D1[134])}
            D1[131] = D1[126](table.unpack(D1[133]))
            D1[132] = _U.u_D131
            D1[133] = _U.fn47
            D1[135] = _U.fn36
            D1[137] = 205580327%12092468
            D1[136] = {D1[135](D1[137])}
            D1[134] = D1[133](table.unpack(D1[136]))
            D1[126] = D1[132][D1[134]]
            D1[132] = _U.fn47
            D1[134] = _U.fn36
            D1[137] = -206477+631234
            D1[136] = D1[137]-416205
            D1[135] = {D1[134](D1[136])}
            D1[133] = D1[132](table.unpack(D1[135]))
            D1[132] = _F.fn_131
            D1[125] = {[D1[127]]=D1[128],[D1[129]]=D1[130],[D1[131]]=D1[126];[D1[133]]=D1[132]}
            D1[121] = D1[114].Toggle
            D1[121] = D1[121](D1[114],D1[125])
            D1[126] = _U.fn47
            D1[128] = _U.fn36
            D1[133] = -111482+-379659
            D1[134] = -883985- -210589
            D1[132] = D1[133]-D1[134]
            D1[130] = 190844-D1[132]
            D1[129] = {D1[128](D1[130])}
            D1[127] = D1[126](table.unpack(D1[129]))
            D1[126] = _U.fn47
            D1[129] = _U.fn36
            D1[139] = 1107564878%8580382
            D1[137] = -124789-D1[139]
            D1[135] = -361036-D1[137]
            D1[133] = 1199802-D1[135]
            D1[132] = D1[133]+-449245
            D1[135] = -353372- -25796
            D1[133] = -610227-D1[135]
            D1[131] = D1[132]+D1[133]
            D1[130] = {D1[129](D1[131])}
            D1[128] = D1[126](table.unpack(D1[130]))
            D1[126] = _U.fn47
            D1[130] = _U.fn36
            D1[132] = 284888857%2141958
            D1[131] = {D1[130](D1[132])}
            D1[129] = D1[126](table.unpack(D1[131]))
            D1[132] = 19258374942845%437690476254
            D1[140] = 93253446%11655278
            D1[139] = D1[140]-300315
            D1[138] = D1[139]+710518
            D1[136] = 1153890-D1[138]
            D1[135] = D1[136]+2430254717
            D1[133] = 624902+D1[135]
            D1[131] = D1[132]%D1[133]
            D1[130] = D1[131]- -280159
            D1[126] = D1[130]%11284563
            D1[130] = _U.fn47
            D1[132] = _U.fn36
            D1[135] = 1248424300%7382270
            D1[134] = D1[135]-812099
            D1[133] = {D1[132](D1[134])}
            D1[131] = D1[130](table.unpack(D1[133]))
            D1[132] = _U.fn47
            D1[134] = _U.fn36
            D1[136] = 724987-716719
            D1[135] = {D1[134](D1[136])}
            D1[133] = D1[132](table.unpack(D1[135]))
            D1[132] = -531052- -531082
            D1[134] = _U.fn47
            D1[136] = _U.fn36
            D1[141] = -179808+-798813
            D1[139] = 63007+D1[141]
            D1[138] = D1[139]- -924484
            D1[137] = {D1[136](D1[138])}
            D1[135] = D1[134](table.unpack(D1[137]))
            D1[137] = 88658+-665919
            D1[134] = 577381+D1[137]
            D1[136] = _U.fn47
            D1[138] = _U.fn36
            D1[140] = -487741+496439
            D1[139] = {D1[138](D1[140])}
            D1[137] = D1[136](table.unpack(D1[139]))
            D1[138] = _U.u_D131
            D1[139] = _U.fn47
            D1[141] = _U.fn36
            D1[143] = 83899580%3813220
            D1[142] = {D1[141](D1[143])}
            D1[140] = D1[139](table.unpack(D1[142]))
            D1[136] = D1[138][D1[140]]
            D1[130] = {[D1[133]]=D1[132];[D1[135]]=D1[134],[D1[137]]=D1[136]}
            D1[132] = _U.fn47
            D1[134] = _U.fn36
            D1[143] = 1516537-825301
            D1[141] = 4210296131-D1[143]
            D1[140] = D1[141]%23210548
            D1[138] = 345808+D1[140]
            D1[136] = 61899478%D1[138]
            D1[135] = {D1[134](D1[136])}
            D1[133] = D1[132](table.unpack(D1[135]))
            D1[132] = _U.fn47
            D1[135] = _U.fn36
            D1[137] = 1539360610%15091685
            D1[136] = {D1[135](D1[137])}
            D1[134] = D1[132](table.unpack(D1[136]))
            D1[132] = _U.fn47
            D1[136] = _U.fn36
            D1[138] = 95465259%2579911
            D1[137] = {D1[136](D1[138])}
            D1[135] = D1[132](table.unpack(D1[137]))
            D1[132] = _F.fn_132
            D1[125] = {[D1[127]]=D1[128],[D1[129]]=D1[126],[D1[131]]=D1[130];[D1[133]]=D1[134],[D1[135]]=D1[132]}
            D1[121] = D1[114].Slider
            D1[121] = D1[121](D1[114],D1[125])
            D1[126] = _U.fn47
            D1[128] = _U.fn36
            D1[130] = 33129-24540
            D1[129] = {D1[128](D1[130])}
            D1[127] = D1[126](table.unpack(D1[129]))
            D1[126] = _U.fn47
            D1[129] = _U.fn36
            D1[131] = -797378+806086
            D1[130] = {D1[129](D1[131])}
            D1[128] = D1[126](table.unpack(D1[130]))
            D1[126] = _U.fn47
            D1[130] = _U.fn36
            D1[132] = 864062-855183
            D1[131] = {D1[130](D1[132])}
            D1[129] = D1[126](table.unpack(D1[131]))
            D1[126] = _U.fn47
            D1[131] = _U.fn36
            D1[133] = -724167- -733013
            D1[132] = {D1[131](D1[133])}
            D1[130] = D1[126](table.unpack(D1[132]))
            D1[126] = _U.fn47
            D1[132] = _U.fn36
            D1[134] = 156824733%15681586
            D1[133] = {D1[132](D1[134])}
            D1[131] = D1[126](table.unpack(D1[133]))
            D1[126] = _U.fn47
            D1[133] = _U.fn36
            D1[135] = 978644333%8816536
            D1[134] = {D1[133](D1[135])}
            D1[132] = D1[126](table.unpack(D1[134]))
            D1[126] = _U.fn47
            D1[134] = _U.fn36
            D1[139] = 530171575356%2071014955
            D1[137] = 183584164830%D1[139]
            D1[136] = D1[137]%16229253
            D1[135] = {D1[134](D1[136])}
            D1[133] = D1[126](table.unpack(D1[135]))
            D1[134] = _U.u_D131
            D1[135] = _U.fn47
            D1[137] = _U.fn36
            D1[139] = 38930553%9730429
            D1[138] = {D1[137](D1[139])}
            D1[136] = D1[135](table.unpack(D1[138]))
            D1[126] = D1[134][D1[136]]
            D1[134] = _U.fn47
            D1[136] = _U.fn36
            D1[141] = 1237279774%6614647
            D1[139] = 858918-D1[141]
            D1[138] = D1[139]-509581
            D1[137] = {D1[136](D1[138])}
            D1[135] = D1[134](table.unpack(D1[137]))
            D1[134] = _F.fn_133
            D1[125] = {[D1[127]]=D1[128],[D1[129]]=D1[130];[D1[131]]=D1[132],[D1[133]]=D1[126],[D1[135]]=D1[134]}
            D1[121] = D1[114].Toggle
            D1[121] = D1[121](D1[114],D1[125])
            D1[126] = _U.fn47
            D1[128] = _U.fn36
            D1[139] = -1165352- -795430
            D1[138] = D1[139]-63858
            D1[139] = 996299-847046
            D1[137] = D1[138]+D1[139]
            D1[136] = D1[137]-132460
            D1[134] = 557590-D1[136]
            D1[132] = 1262906-D1[134]
            D1[130] = 296918-D1[132]
            D1[129] = {D1[128](D1[130])}
            D1[127] = D1[126](table.unpack(D1[129]))
            D1[126] = _U.fn47
            D1[129] = _U.fn36
            D1[131] = 151678234%12639156
            D1[130] = {D1[129](D1[131])}
            D1[128] = D1[126](table.unpack(D1[130]))
            D1[126] = _U.fn47
            D1[130] = _U.fn36
            D1[132] = 6493+2386
            D1[131] = {D1[130](D1[132])}
            D1[129] = D1[126](table.unpack(D1[131]))
            D1[126] = _U.fn47
            D1[131] = _U.fn36
            D1[134] = 169211+1028705369
            D1[133] = D1[134]%8793728
            D1[132] = {D1[131](D1[133])}
            D1[130] = D1[126](table.unpack(D1[132]))
            D1[126] = _U.fn47
            D1[132] = _U.fn36
            D1[135] = -197289+1229548
            D1[136] = 867570- -156401
            D1[134] = D1[135]-D1[136]
            D1[133] = {D1[132](D1[134])}
            D1[131] = D1[126](table.unpack(D1[133]))
            D1[126] = _U.fn47
            D1[133] = _U.fn36
            D1[135] = 2061187551%8624179
            D1[134] = {D1[133](D1[135])}
            D1[132] = D1[126](table.unpack(D1[134]))
            D1[125] = {[D1[127]]=D1[128],[D1[129]]=D1[130],[D1[131]]=D1[132]}
            D1[121] = D1[115].Paragraph
            D1[121] = D1[121](D1[115],D1[125])
            D1[121] = D1[115].Divider
            D1[121] = D1[121](D1[115])
            D1[126] = _U.fn47
            D1[128] = _U.fn36
            D1[130] = 441176+-432587
            D1[129] = {D1[128](D1[130])}
            D1[127] = D1[126](table.unpack(D1[129]))
            D1[126] = _U.fn47
            D1[129] = _U.fn36
            D1[131] = 805517-796930
            D1[130] = {D1[129](D1[131])}
            D1[128] = D1[126](table.unpack(D1[130]))
            D1[126] = _U.fn47
            D1[130] = _U.fn36
            D1[134] = 86987+-498384
            D1[132] = -402927-D1[134]
            D1[131] = {D1[130](D1[132])}
            D1[129] = D1[126](table.unpack(D1[131]))
            D1[126] = _U.fn47
            D1[131] = _U.fn36
            D1[136] = -517505-12779
            D1[134] = -438461-D1[136]
            D1[133] = D1[134]+-83265
            D1[132] = {D1[131](D1[133])}
            D1[130] = D1[126](table.unpack(D1[132]))
            D1[126] = _U.fn47
            D1[132] = _U.fn36
            D1[134] = 23167310%11579379
            D1[133] = {D1[132](D1[134])}
            D1[131] = D1[126](table.unpack(D1[133]))
            D1[126] = _F.fn_134
            D1[125] = {[D1[127]]=D1[128],[D1[129]]=D1[130];[D1[131]]=D1[126]}
            D1[121] = D1[115].Button
            D1[121] = D1[121](D1[115],D1[125])
            D1[126] = _U.fn47
            D1[128] = _U.fn36
            D1[131] = 600681-96955
            D1[130] = D1[131]+-495137
            D1[129] = {D1[128](D1[130])}
            D1[127] = D1[126](table.unpack(D1[129]))
            D1[126] = _U.fn47
            D1[129] = _U.fn36
            D1[132] = 788605+1642402616
            D1[131] = D1[132]%13359208
            D1[130] = {D1[129](D1[131])}
            D1[128] = D1[126](table.unpack(D1[130]))
            D1[126] = _U.fn47
            D1[130] = _U.fn36
            D1[134] = 2129616950%13912659
            D1[132] = 988593-D1[134]
            D1[131] = {D1[130](D1[132])}
            D1[129] = D1[126](table.unpack(D1[131]))
            D1[126] = _U.fn47
            D1[131] = _U.fn36
            D1[135] = -479164- -768116
            D1[133] = -280364+D1[135]
            D1[132] = {D1[131](D1[133])}
            D1[130] = D1[126](table.unpack(D1[132]))
            D1[126] = _U.fn47
            D1[132] = _U.fn36
            D1[134] = 533137052%3554190
            D1[133] = {D1[132](D1[134])}
            D1[131] = D1[126](table.unpack(D1[133]))
            D1[126] = _F.fn_135
            D1[125] = {[D1[127]]=D1[128],[D1[129]]=D1[130],[D1[131]]=D1[126]}
            D1[121] = D1[115].Button
            D1[121] = D1[121](D1[115],D1[125])
            D1[121] = D1[115].Divider
            D1[121] = D1[121](D1[115])
            D1[126] = _U.fn47
            D1[128] = _U.fn36
            D1[130] = 454068+-445479
            D1[129] = {D1[128](D1[130])}
            D1[127] = D1[126](table.unpack(D1[129]))
            D1[126] = _U.fn47
            D1[129] = _U.fn36
            D1[131] = 2046403246%9607488
            D1[130] = {D1[129](D1[131])}
            D1[128] = D1[126](table.unpack(D1[130]))
            D1[126] = _U.fn47
            D1[130] = _U.fn36
            D1[132] = 1347351597%7362531
            D1[131] = {D1[130](D1[132])}
            D1[129] = D1[126](table.unpack(D1[131]))
            D1[126] = _U.fn47
            D1[131] = _U.fn36
            D1[133] = 2385484285%9736636
            D1[132] = {D1[131](D1[133])}
            D1[130] = D1[126](table.unpack(D1[132]))
            D1[126] = _U.fn47
            D1[132] = _U.fn36
            D1[135] = 467052+-983421
            D1[134] = D1[135]+524940
            D1[133] = {D1[132](D1[134])}
            D1[131] = D1[126](table.unpack(D1[133]))
            D1[126] = _U.fn47
            D1[133] = _U.fn36
            D1[137] = 1043824+892330399
            D1[136] = D1[137]%24548109
            D1[135] = D1[136]%1376272
            D1[134] = {D1[133](D1[135])}
            D1[132] = D1[126](table.unpack(D1[134]))
            D1[126] = _U.fn47
            D1[134] = _U.fn36
            D1[140] = -2056594- -1021886
            D1[138] = 739672039-D1[140]
            D1[137] = D1[138]%8227047
            D1[138] = 687825+-951469
            D1[136] = D1[137]+D1[138]
            D1[135] = {D1[134](D1[136])}
            D1[133] = D1[126](table.unpack(D1[135]))
            D1[126] = _U.fn47
            D1[135] = _U.fn36
            D1[137] = 400753-392191
            D1[136] = {D1[135](D1[137])}
            D1[134] = D1[126](table.unpack(D1[136]))
            D1[126] = _U.fn47
            D1[136] = _U.fn36
            D1[139] = -896899- -779696
            D1[138] = D1[139]+125755
            D1[137] = {D1[136](D1[138])}
            D1[135] = D1[126](table.unpack(D1[137]))
            D1[121] = D1[115].Input
            D1[126] = _F.fn_136
            D1[125] = {[D1[127]]=D1[128],[D1[129]]=D1[130];[D1[131]]=D1[132];[D1[133]]=D1[134],[D1[135]]=D1[126]}
            D1[121] = D1[121](D1[115],D1[125])
            D1[126] = _U.fn47
            D1[128] = _U.fn36
            D1[131] = 4777714- -545195
            D1[132] = 76319+-49479
            D1[130] = D1[131]%D1[132]
            D1[129] = {D1[128](D1[130])}
            D1[127] = D1[126](table.unpack(D1[129]))
            D1[126] = _U.fn47
            D1[129] = _U.fn36
            D1[131] = 543906+-535316
            D1[130] = {D1[129](D1[131])}
            D1[128] = D1[126](table.unpack(D1[130]))
            D1[126] = _U.fn47
            D1[130] = _U.fn36
            D1[133] = 456563+-545217
            D1[136] = -701048- -407375
            D1[134] = -196549-D1[136]
            D1[132] = D1[133]+D1[134]
            D1[131] = {D1[130](D1[132])}
            D1[129] = D1[126](table.unpack(D1[131]))
            D1[126] = _U.fn47
            D1[131] = _U.fn36
            D1[133] = -483126- -491757
            D1[132] = {D1[131](D1[133])}
            D1[130] = D1[126](table.unpack(D1[132]))
            D1[126] = _U.fn47
            D1[132] = _U.fn36
            D1[135] = 342347153868%1686455911
            D1[134] = D1[135]%11936534
            D1[133] = {D1[132](D1[134])}
            D1[131] = D1[126](table.unpack(D1[133]))
            D1[126] = _F.fn_137
            D1[125] = {[D1[127]]=D1[128];[D1[129]]=D1[130];[D1[131]]=D1[126]}
            D1[121] = D1[115].Button
            D1[121] = D1[121](D1[115],D1[125])
            D1[121] = D1[115].Divider
            D1[121] = D1[121](D1[115])
            D1[126] = _U.fn47
            D1[128] = _U.fn36
            D1[132] = -252252- -536031
            D1[133] = 226986+-865542
            D1[131] = D1[132]+D1[133]
            D1[130] = D1[131]- -363366
            D1[129] = {D1[128](D1[130])}
            D1[127] = D1[126](table.unpack(D1[129]))
            D1[126] = _U.fn47
            D1[129] = _U.fn36
            D1[131] = 1380851934%8122610
            D1[130] = {D1[129](D1[131])}
            D1[128] = D1[126](table.unpack(D1[130]))
            D1[126] = _U.fn47
            D1[130] = _U.fn36
            D1[132] = 711684+-703214
            D1[131] = {D1[130](D1[132])}
            D1[129] = D1[126](table.unpack(D1[131]))
            D1[126] = _U.fn47
            D1[131] = _U.fn36
            D1[135] = -576070- -612145
            D1[133] = -27793+D1[135]
            D1[132] = {D1[131](D1[133])}
            D1[130] = D1[126](table.unpack(D1[132]))
            D1[126] = _U.fn47
            D1[132] = _U.fn36
            D1[134] = 1054180047%16218023
            D1[133] = {D1[132](D1[134])}
            D1[121] = D1[115].Button
            D1[131] = D1[126](table.unpack(D1[133]))
            D1[126] = _F.fn_138
            D1[125] = {[D1[127]]=D1[128];[D1[129]]=D1[130];[D1[131]]=D1[126]}
            D1[121] = D1[121](D1[115],D1[125])
            D1[126] = _U.fn47
            D1[128] = _U.fn36
            D1[130] = 367021-358432
            D1[129] = {D1[128](D1[130])}
            D1[127] = D1[126](table.unpack(D1[129]))
            D1[126] = _U.fn47
            D1[129] = _U.fn36
            D1[131] = -912804+921639
            D1[130] = {D1[129](D1[131])}
            D1[128] = D1[126](table.unpack(D1[130]))
            D1[126] = _U.fn47
            D1[130] = _U.fn36
            D1[132] = 3219685062%16343536
            D1[131] = {D1[130](D1[132])}
            D1[129] = D1[126](table.unpack(D1[131]))
            D1[126] = _U.fn47
            D1[131] = _U.fn36
            D1[133] = 107146373%7652707
            D1[132] = {D1[131](D1[133])}
            D1[130] = D1[126](table.unpack(D1[132]))
            D1[126] = _U.fn47
            D1[132] = _U.fn36
            D1[134] = 593417165%11635463
            D1[133] = {D1[132](D1[134])}
            D1[131] = D1[126](table.unpack(D1[133]))
            D1[121] = D1[115].Button
            D1[126] = _F.fn_139
            D1[125] = {[D1[127]]=D1[128],[D1[129]]=D1[130];[D1[131]]=D1[126]}
            D1[121] = D1[121](D1[115],D1[125])
            D1[126] = _U.fn47
            D1[128] = _U.fn36
            D1[130] = -849822+858411
            D1[129] = {D1[128](D1[130])}
            D1[127] = D1[126](table.unpack(D1[129]))
            D1[126] = _U.fn47
            D1[129] = _U.fn36
            D1[131] = -9222+17641
            D1[130] = {D1[129](D1[131])}
            D1[128] = D1[126](table.unpack(D1[130]))
            D1[126] = _U.fn47
            D1[130] = _U.fn36
            D1[132] = 804637+-795758
            D1[131] = {D1[130](D1[132])}
            D1[129] = D1[126](table.unpack(D1[131]))
            D1[126] = _U.fn47
            D1[131] = _U.fn36
            D1[133] = 228865120%3467521
            D1[132] = {D1[131](D1[133])}
            D1[130] = D1[126](table.unpack(D1[132]))
            D1[126] = _U.fn47
            D1[132] = _U.fn36
            D1[134] = 382173884%2196354
            D1[133] = {D1[132](D1[134])}
            D1[131] = D1[126](table.unpack(D1[133]))
            D1[126] = _U.fn47
            D1[133] = _U.fn36
            D1[137] = -608984+793468
            D1[138] = 92341+1333590641
            D1[136] = D1[137]+D1[138]
            D1[135] = D1[136]%16673240
            D1[121] = D1[116].Paragraph
            D1[134] = {D1[133](D1[135])}
            D1[132] = D1[126](table.unpack(D1[134]))
            D1[125] = {[D1[127]]=D1[128],[D1[129]]=D1[130],[D1[131]]=D1[132]}
            D1[121] = D1[121](D1[116],D1[125])
            D1[121] = D1[116].Divider
            D1[121] = D1[121](D1[116])
            D1[126] = _U.fn47
            D1[128] = _U.fn36
            D1[130] = -508599- -517188
            D1[129] = {D1[128](D1[130])}
            D1[127] = D1[126](table.unpack(D1[129]))
            D1[126] = _U.fn47
            D1[129] = _U.fn36
            D1[133] = 14610854- -763630
            D1[131] = 1598954664%D1[133]
            D1[130] = {D1[129](D1[131])}
            D1[128] = D1[126](table.unpack(D1[130]))
            D1[126] = _U.fn47
            D1[130] = _U.fn36
            D1[132] = -733238+741708
            D1[131] = {D1[130](D1[132])}
            D1[129] = D1[126](table.unpack(D1[131]))
            D1[126] = _U.fn47
            D1[131] = _U.fn36
            D1[133] = 320627+-312149
            D1[132] = {D1[131](D1[133])}
            D1[130] = D1[126](table.unpack(D1[132]))
            D1[126] = _U.fn47
            D1[132] = _U.fn36
            D1[139] = 130301+604371896
            D1[137] = -756144+D1[139]
            D1[138] = -899346+17659695
            D1[136] = D1[137]%D1[138]
            D1[134] = -364937+D1[136]
            D1[133] = {D1[132](D1[134])}
            D1[121] = D1[116].Button
            D1[131] = D1[126](table.unpack(D1[133]))
            D1[126] = _F.fn_140
            D1[125] = {[D1[127]]=D1[128],[D1[129]]=D1[130];[D1[131]]=D1[126]}
            D1[121] = D1[121](D1[116],D1[125])
            D1[126] = _U.fn47
            D1[128] = _U.fn36
            D1[131] = -255745+255201500
            D1[130] = D1[131]%11588053
            D1[129] = {D1[128](D1[130])}
            D1[127] = D1[126](table.unpack(D1[129]))
            D1[126] = _U.fn47
            D1[129] = _U.fn36
            D1[131] = 609467829%3348679
            D1[130] = {D1[129](D1[131])}
            D1[128] = D1[126](table.unpack(D1[130]))
            D1[126] = _U.fn47
            D1[130] = _U.fn36
            D1[135] = 552596-370923
            D1[134] = D1[135]+-135592
            D1[132] = 54551-D1[134]
            D1[131] = {D1[130](D1[132])}
            D1[129] = D1[126](table.unpack(D1[131]))
            D1[126] = _U.fn47
            D1[131] = _U.fn36
            D1[133] = -249615- -257826
            D1[132] = {D1[131](D1[133])}
            D1[130] = D1[126](table.unpack(D1[132]))
            D1[126] = _U.fn47
            D1[132] = _U.fn36
            D1[134] = -416072- -424624
            D1[133] = {D1[132](D1[134])}
            D1[131] = D1[126](table.unpack(D1[133]))
            D1[126] = _F.fn_141
            D1[125] = {[D1[127]]=D1[128];[D1[129]]=D1[130],[D1[131]]=D1[126]}
            D1[121] = D1[116].Button
            D1[121] = D1[121](D1[116],D1[125])
            D1[126] = _U.fn47
            D1[128] = _U.fn36
            D1[130] = 656723+-648134
            D1[129] = {D1[128](D1[130])}
            D1[127] = D1[126](table.unpack(D1[129]))
            D1[126] = _U.fn47
            D1[129] = _U.fn36
            D1[131] = 452728771%5264187
            D1[130] = {D1[129](D1[131])}
            D1[128] = D1[126](table.unpack(D1[130]))
            D1[126] = _U.fn47
            D1[130] = _U.fn36
            D1[132] = 454461+-445991
            D1[131] = {D1[130](D1[132])}
            D1[129] = D1[126](table.unpack(D1[131]))
            D1[126] = _U.fn47
            D1[131] = _U.fn36
            D1[133] = 2983088907%16124757
            D1[132] = {D1[131](D1[133])}
            D1[130] = D1[126](table.unpack(D1[132]))
            D1[126] = _U.fn47
            D1[132] = _U.fn36
            D1[136] = 109111+817011
            D1[134] = 934674-D1[136]
            D1[133] = {D1[132](D1[134])}
            D1[131] = D1[126](table.unpack(D1[133]))
            D1[121] = D1[116].Button
            D1[126] = _F.fn_142
            D1[125] = {[D1[127]]=D1[128];[D1[129]]=D1[130];[D1[131]]=D1[126]}
            D1[121] = D1[121](D1[116],D1[125])
            D1[126] = _U.fn47
            D1[128] = _U.fn36
            D1[130] = 756708-748119
            D1[129] = {D1[128](D1[130])}
            D1[127] = D1[126](table.unpack(D1[129]))
            D1[126] = _U.fn47
            D1[129] = _U.fn36
            D1[131] = 664106+-655706
            D1[130] = {D1[129](D1[131])}
            D1[128] = D1[126](table.unpack(D1[130]))
            D1[126] = _U.fn47
            D1[130] = _U.fn36
            D1[132] = 246847-238423
            D1[131] = {D1[130](D1[132])}
            D1[129] = D1[126](table.unpack(D1[131]))
            D1[126] = _U.fn47
            D1[131] = _U.fn36
            D1[133] = 1980630862%12696299
            D1[132] = {D1[131](D1[133])}
            D1[130] = D1[126](table.unpack(D1[132]))
            D1[126] = _U.fn47
            D1[132] = _U.fn36
            D1[135] = -317399+1192131
            D1[134] = D1[135]-866161
            D1[133] = {D1[132](D1[134])}
            D1[131] = D1[126](table.unpack(D1[133]))
            D1[126] = _U.fn47
            D1[133] = _U.fn36
            D1[135] = 1267782875%11319415
            D1[134] = {D1[133](D1[135])}
            D1[132] = D1[126](table.unpack(D1[134]))
            D1[126] = _U.fn47
            D1[134] = _U.fn36
            D1[136] = -860736- -869609
            D1[135] = {D1[134](D1[136])}
            D1[133] = D1[126](table.unpack(D1[135]))
            D1[126] = _U.fn47
            D1[135] = _U.fn36
            D1[140] = 31746- -500114
            D1[139] = D1[140]+-969007
            D1[137] = 445869+D1[139]
            D1[136] = {D1[135](D1[137])}
            D1[134] = D1[126](table.unpack(D1[136]))
            D1[126] = _U.fn47
            D1[136] = _U.fn36
            D1[138] = 218771+-210219
            D1[137] = {D1[136](D1[138])}
            D1[121] = D1[116].Input
            D1[135] = D1[126](table.unpack(D1[137]))
            D1[126] = _F.fn_143
            D1[125] = {[D1[127]]=D1[128],[D1[129]]=D1[130],[D1[131]]=D1[132],[D1[133]]=D1[134];[D1[135]]=D1[126]}
            D1[121] = D1[121](D1[116],D1[125])
            D1[126] = _U.fn47
            D1[128] = _U.fn36
            D1[130] = 709671-701082
            D1[129] = {D1[128](D1[130])}
            D1[127] = D1[126](table.unpack(D1[129]))
            D1[126] = _U.fn47
            D1[129] = _U.fn36
            D1[136] = 10549361- -557279
            D1[134] = 2278855414%D1[136]
            D1[133] = D1[134]-941893
            D1[131] = -1043909+D1[133]
            D1[130] = {D1[129](D1[131])}
            D1[128] = D1[126](table.unpack(D1[130]))
            D1[126] = _U.fn47
            D1[130] = _U.fn36
            D1[132] = 838151+-829681
            D1[131] = {D1[130](D1[132])}
            D1[129] = D1[126](table.unpack(D1[131]))
            D1[126] = _U.fn47
            D1[131] = _U.fn36
            D1[133] = 817370772%4347673
            D1[132] = {D1[131](D1[133])}
            D1[130] = D1[126](table.unpack(D1[132]))
            D1[126] = _U.fn47
            D1[132] = _U.fn36
            D1[135] = -785953+2591984255
            D1[134] = D1[135]%12639950
            D1[133] = {D1[132](D1[134])}
            D1[131] = D1[126](table.unpack(D1[133]))
            D1[121] = D1[116].Button
            D1[126] = _F.fn_144
            D1[125] = {[D1[127]]=D1[128];[D1[129]]=D1[130];[D1[131]]=D1[126]}
            D1[121] = D1[121](D1[116],D1[125])
            D1[126] = _U.fn47
            D1[128] = _U.fn36
            D1[130] = 337786970%2266969
            D1[129] = {D1[128](D1[130])}
            D1[127] = D1[126](table.unpack(D1[129]))
            D1[126] = _U.fn47
            D1[129] = _U.fn36
            D1[133] = -1685239- -1040516
            D1[131] = 653232+D1[133]
            D1[130] = {D1[129](D1[131])}
            D1[128] = D1[126](table.unpack(D1[130]))
            D1[126] = _U.fn47
            D1[130] = _U.fn36
            D1[133] = -76383+-678902
            D1[132] = D1[133]- -764164
            D1[131] = {D1[130](D1[132])}
            D1[129] = D1[126](table.unpack(D1[131]))
            D1[126] = _U.fn47
            D1[131] = _U.fn36
            D1[137] = 242379175%1604888
            D1[136] = D1[137]+-715494
            D1[135] = D1[136]+1284429
            D1[133] = -601226+D1[135]
            D1[132] = {D1[131](D1[133])}
            D1[130] = D1[126](table.unpack(D1[132]))
            D1[126] = _U.fn47
            D1[132] = _U.fn36
            D1[135] = 1049642-452058
            D1[134] = D1[135]-589296
            D1[133] = {D1[132](D1[134])}
            D1[131] = D1[126](table.unpack(D1[133]))
            D1[126] = _U.fn47
            D1[133] = _U.fn36
            D1[137] = 973796+12074233
            D1[121] = D1[117].Paragraph
            D1[135] = 965562771%D1[137]
            D1[134] = {D1[133](D1[135])}
            D1[132] = D1[126](table.unpack(D1[134]))
            D1[125] = {[D1[127]]=D1[128];[D1[129]]=D1[130];[D1[131]]=D1[132]}
            D1[121] = D1[121](D1[117],D1[125])
            D1[121] = D1[117].Divider
            D1[121] = D1[121](D1[117])
            D1[126] = _U.fn47
            D1[128] = _U.fn36
            D1[130] = 380668459%2003473
            D1[129] = {D1[128](D1[130])}
            D1[127] = D1[126](table.unpack(D1[129]))
            D1[126] = _U.fn47
            D1[129] = _U.fn36
            D1[131] = -865954+874443
            D1[130] = {D1[129](D1[131])}
            D1[128] = D1[126](table.unpack(D1[130]))
            D1[126] = _U.fn47
            D1[130] = _U.fn36
            D1[134] = 277321+-360979
            D1[132] = -74779-D1[134]
            D1[131] = {D1[130](D1[132])}
            D1[129] = D1[126](table.unpack(D1[131]))
            D1[126] = _U.fn47
            D1[131] = _U.fn36
            D1[133] = 900206+-891830
            D1[132] = {D1[131](D1[133])}
            D1[130] = D1[126](table.unpack(D1[132]))
            D1[126] = _U.fn47
            D1[132] = _U.fn36
            D1[135] = 60405932562%816417462
            D1[134] = D1[135]%7839316
            D1[133] = {D1[132](D1[134])}
            D1[131] = D1[126](table.unpack(D1[133]))
            D1[126] = _U.fn47
            D1[133] = _U.fn36
            D1[138] = 304421-838637
            D1[136] = 392106+D1[138]
            D1[135] = D1[136]+150485
            D1[134] = {D1[133](D1[135])}
            D1[132] = D1[126](table.unpack(D1[134]))
            D1[125] = {[D1[127]]=D1[128],[D1[129]]=D1[130];[D1[131]]=D1[132]}
            D1[121] = D1[117].Paragraph
            D1[121] = D1[121](D1[117],D1[125])
            D1[125] = A()
            _U.u_D1125 = D1[121]
            D1[127] = _U.fn47
            D1[129] = _U.fn36
            D1[135] = 111056590722%2056720391
            D1[133] = 225532034305%D1[135]
            D1[132] = D1[133]- -789606
            D1[131] = D1[132]%12503837
            D1[130] = {D1[129](D1[131])}
            D1[128] = D1[127](table.unpack(D1[130]))
            D1[127] = _U.fn47
            D1[130] = _U.fn36
            D1[132] = 429663-420872
            D1[131] = {D1[130](D1[132])}
            D1[129] = D1[127](table.unpack(D1[131]))
            D1[127] = _U.fn47
            D1[131] = _U.fn36
            D1[135] = 14311222-590784
            D1[133] = 535105552%D1[135]
            D1[132] = {D1[131](D1[133])}
            D1[130] = D1[127](table.unpack(D1[132]))
            D1[127] = _U.fn47
            D1[132] = _U.fn36
            D1[134] = -48264+56762
            D1[133] = {D1[132](D1[134])}
            D1[131] = D1[127](table.unpack(D1[133]))
            D1[127] = _U.fn47
            D1[133] = _U.fn36
            D1[138] = 985701515409%492857703232
            D1[140] = 161053+53788252
            D1[139] = D1[140]%1325356
            D1[137] = D1[138]-D1[139]
            D1[142] = 179775+1308539
            D1[140] = -621200+D1[142]
            D1[139] = D1[140]+-1813921
            D1[138] = D1[139]+2134536773
            D1[136] = D1[137]%D1[138]
            D1[139] = 18261539- -668772
            D1[137] = 3896752970%D1[139]
            D1[135] = D1[136]%D1[137]
            D1[134] = {D1[133](D1[135])}
            D1[121] = D1[117].Button
            D1[132] = D1[127](table.unpack(D1[134]))
            D1[127] = _F.copyToClipboard_3
            D1[126] = {[D1[128]]=D1[129];[D1[130]]=D1[131],[D1[132]]=D1[127]}
            D1[121] = D1[121](D1[117],D1[126])
            D1[127] = _U.fn47
            D1[129] = _U.fn36
            D1[131] = 1515799789%10827080
            D1[130] = {D1[129](D1[131])}
            D1[128] = D1[127](table.unpack(D1[130]))
            D1[127] = _U.fn47
            D1[130] = _U.fn36
            D1[134] = 725725+-1245220
            D1[132] = -510861-D1[134]
            D1[131] = {D1[130](D1[132])}
            D1[129] = D1[127](table.unpack(D1[131]))
            D1[127] = _U.fn47
            D1[131] = _U.fn36
            D1[136] = -1338562- -471917
            D1[134] = 955587+D1[136]
            D1[133] = D1[134]-80472
            D1[132] = {D1[131](D1[133])}
            D1[130] = D1[127](table.unpack(D1[132]))
            D1[127] = _U.fn47
            D1[132] = _U.fn36
            D1[134] = 9798391%68461
            D1[133] = {D1[132](D1[134])}
            D1[131] = D1[127](table.unpack(D1[133]))
            D1[127] = _U.fn47
            D1[133] = _U.fn36
            D1[135] = 376879818%2654023
            D1[134] = {D1[133](D1[135])}
            D1[121] = D1[117].Button
            D1[132] = D1[127](table.unpack(D1[134]))
            D1[127] = _F.serverHop
            D1[126] = {[D1[128]]=D1[129];[D1[130]]=D1[131];[D1[132]]=D1[127]}
            D1[121] = D1[121](D1[117],D1[126])
            D1[127] = _U.fn47
            D1[129] = _U.fn36
            D1[131] = 1666- -6923
            D1[130] = {D1[129](D1[131])}
            D1[128] = D1[127](table.unpack(D1[130]))
            D1[127] = _U.fn47
            D1[130] = _U.fn36
            D1[132] = -239915- -248343
            D1[131] = {D1[130](D1[132])}
            D1[129] = D1[127](table.unpack(D1[131]))
            D1[127] = _U.fn47
            D1[131] = _U.fn36
            D1[137] = 2913774939%15746576
            D1[136] = D1[137]-574789
            D1[134] = 804185413-D1[136]
            D1[133] = D1[134]%3961051
            D1[132] = {D1[131](D1[133])}
            D1[130] = D1[127](table.unpack(D1[132]))
            D1[127] = _U.fn47
            D1[132] = _U.fn36
            D1[136] = 827303+-306679
            D1[134] = -511762+D1[136]
            D1[133] = {D1[132](D1[134])}
            D1[131] = D1[127](table.unpack(D1[133]))
            D1[127] = _U.fn47
            D1[133] = _U.fn36
            D1[135] = 175313-166761
            D1[134] = {D1[133](D1[135])}
            D1[132] = D1[127](table.unpack(D1[134]))
            D1[127] = _F.fn_147
            D1[121] = D1[117].Button
            D1[126] = {[D1[128]]=D1[129],[D1[130]]=D1[131];[D1[132]]=D1[127]}
            D1[121] = D1[121](D1[117],D1[126])
            D1[127] = _U.fn47
            D1[129] = _U.fn36
            D1[131] = 498442-489853
            D1[130] = {D1[129](D1[131])}
            D1[128] = D1[127](table.unpack(D1[130]))
            D1[127] = _U.fn47
            D1[130] = _U.fn36
            D1[133] = 70695818062%1262514494
            D1[132] = D1[133]%11752449
            D1[131] = {D1[130](D1[132])}
            D1[129] = D1[127](table.unpack(D1[131]))
            D1[127] = _U.fn47
            D1[131] = _U.fn36
            D1[134] = 632933544-675753
            D1[133] = D1[134]%8660944
            D1[132] = {D1[131](D1[133])}
            D1[130] = D1[127](table.unpack(D1[132]))
            D1[127] = _U.fn47
            D1[132] = _U.fn36
            D1[134] = 107571-98710
            D1[133] = {D1[132](D1[134])}
            D1[131] = D1[127](table.unpack(D1[133]))
            D1[127] = _U.fn47
            D1[133] = _U.fn36
            D1[138] = 852390+-996237
            D1[137] = D1[138]-160665
            D1[135] = -296224-D1[137]
            D1[134] = {D1[133](D1[135])}
            D1[132] = D1[127](table.unpack(D1[134]))
            D1[127] = _U.fn47
            D1[134] = _U.fn36
            D1[136] = 190314-182065
            D1[135] = {D1[134](D1[136])}
            D1[133] = D1[127](table.unpack(D1[135]))
            D1[121] = D1[118].Paragraph
            D1[126] = {[D1[128]]=D1[129];[D1[130]]=D1[131],[D1[132]]=D1[133]}
            D1[121] = D1[121](D1[118],D1[126])
            D1[121] = D1[118].Divider
            D1[121] = D1[121](D1[118])
            D1[127] = _U.fn47
            D1[129] = _U.fn36
            D1[131] = 289371337%7057628
            D1[130] = {D1[129](D1[131])}
            D1[128] = D1[127](table.unpack(D1[130]))
            D1[127] = _U.fn47
            D1[130] = _U.fn36
            D1[132] = 157676+-149396
            D1[131] = {D1[130](D1[132])}
            D1[129] = D1[127](table.unpack(D1[131]))
            D1[127] = _U.fn47
            D1[131] = _U.fn36
            D1[133] = -137112+145991
            D1[132] = {D1[131](D1[133])}
            D1[130] = D1[127](table.unpack(D1[132]))
            D1[127] = _U.fn47
            D1[132] = _U.fn36
            D1[135] = 377280-987868
            D1[134] = D1[135]+618937
            D1[133] = {D1[132](D1[134])}
            D1[131] = D1[127](table.unpack(D1[133]))
            D1[127] = _U.fn47
            D1[133] = _U.fn36
            D1[135] = -5190+13478
            D1[134] = {D1[133](D1[135])}
            D1[132] = D1[127](table.unpack(D1[134]))
            D1[127] = _U.fn47
            D1[134] = _U.fn36
            D1[136] = -70158+78801
            D1[135] = {D1[134](D1[136])}
            D1[133] = D1[127](table.unpack(D1[135]))
            D1[126] = {[D1[128]]=D1[129];[D1[130]]=D1[131];[D1[132]]=D1[133]}
            D1[121] = D1[118].Paragraph
            D1[121] = D1[121](D1[118],D1[126])
            D1[127] = _U.fn47
            D1[129] = _U.fn36
            D1[137] = -841854+824717
            D1[135] = 512256+D1[137]
            D1[133] = -205166+D1[135]
            D1[134] = -865855-351617
            D1[132] = D1[133]+D1[134]
            D1[131] = D1[132]+936108
            D1[130] = {D1[129](D1[131])}
            D1[128] = D1[127](table.unpack(D1[130]))
            D1[127] = _U.fn47
            D1[130] = _U.fn36
            D1[132] = 467227-458742
            D1[131] = {D1[130](D1[132])}
            D1[129] = D1[127](table.unpack(D1[131]))
            D1[127] = _U.fn47
            D1[131] = _U.fn36
            D1[133] = 1033722239%14357130
            D1[132] = {D1[131](D1[133])}
            D1[130] = D1[127](table.unpack(D1[132]))
            D1[127] = _U.fn47
            D1[132] = _U.fn36
            D1[134] = 1008962-1000659
            D1[133] = {D1[132](D1[134])}
            D1[131] = D1[127](table.unpack(D1[133]))
            D1[127] = _U.fn47
            D1[133] = _U.fn36
            D1[136] = 49384047135%357918769
            D1[138] = 35653899412%247704938
            D1[137] = D1[138]%5233730
            D1[135] = D1[136]%D1[137]
            D1[134] = {D1[133](D1[135])}
            D1[132] = D1[127](table.unpack(D1[134]))
            D1[127] = _U.fn47
            D1[134] = _U.fn36
            D1[136] = 66834799%3341321
            D1[135] = {D1[134](D1[136])}
            D1[121] = D1[118].Paragraph
            D1[133] = D1[127](table.unpack(D1[135]))
            D1[126] = {[D1[128]]=D1[129],[D1[130]]=D1[131];[D1[132]]=D1[133]}
            D1[121] = D1[121](D1[118],D1[126])
            D1[127] = _U.fn47
            D1[129] = _U.fn36
            D1[131] = -942045- -950634
            D1[130] = {D1[129](D1[131])}
            D1[128] = D1[127](table.unpack(D1[130]))
            D1[127] = _U.fn47
            D1[130] = _U.fn36
            D1[132] = 3361776962%14490382
            D1[131] = {D1[130](D1[132])}
            D1[129] = D1[127](table.unpack(D1[131]))
            D1[127] = _U.fn47
            D1[131] = _U.fn36
            D1[136] = 225494+22321184
            D1[134] = 298425+D1[136]
            D1[133] = D1[134]%787456
            D1[132] = {D1[131](D1[133])}
            D1[130] = D1[127](table.unpack(D1[132]))
            D1[127] = _U.fn47
            D1[132] = _U.fn36
            D1[137] = 440325414%10807412
            D1[136] = D1[137]-19338
            D1[134] = 1313582201%D1[136]
            D1[133] = {D1[132](D1[134])}
            D1[131] = D1[127](table.unpack(D1[133]))
            D1[127] = _U.fn47
            D1[133] = _U.fn36
            D1[140] = 731349+1082784507
            D1[138] = -286598+D1[140]
            D1[140] = 110214500738%680341224
            D1[139] = D1[140]%20901274
            D1[137] = D1[138]%D1[139]
            D1[136] = D1[137]+3366372831
            D1[135] = D1[136]%15658513
            D1[134] = {D1[133](D1[135])}
            D1[132] = D1[127](table.unpack(D1[134]))
            D1[127] = _U.fn47
            D1[134] = _U.fn36
            D1[136] = 2059859615%8547099
            D1[135] = {D1[134](D1[136])}
            D1[133] = D1[127](table.unpack(D1[135]))
            D1[126] = {[D1[128]]=D1[129];[D1[130]]=D1[131];[D1[132]]=D1[133]}
            D1[121] = D1[118].Paragraph
            D1[121] = D1[121](D1[118],D1[126])
            D1[127] = _U.fn47
            D1[129] = _U.fn36
            D1[131] = -583264- -591853
            D1[130] = {D1[129](D1[131])}
            D1[128] = D1[127](table.unpack(D1[130]))
            D1[127] = _U.fn47
            D1[130] = _U.fn36
            D1[132] = 2970154721%15231519
            D1[131] = {D1[130](D1[132])}
            D1[129] = D1[127](table.unpack(D1[131]))
            D1[127] = _U.fn47
            D1[131] = _U.fn36
            D1[136] = 1297333978%12343636
            D1[134] = -696297+D1[136]
            D1[133] = D1[134]+-547022
            D1[132] = {D1[131](D1[133])}
            D1[130] = D1[127](table.unpack(D1[132]))
            D1[127] = _U.fn47
            D1[132] = _U.fn36
            D1[134] = -889240+897616
            D1[133] = {D1[132](D1[134])}
            D1[131] = D1[127](table.unpack(D1[133]))
            D1[127] = _U.fn47
            D1[133] = _U.fn36
            D1[135] = 327527200%5551168
            D1[134] = {D1[133](D1[135])}
            D1[132] = D1[127](table.unpack(D1[134]))
            D1[127] = _U.fn47
            D1[134] = _U.fn36
            D1[142] = -706138-839464
            D1[140] = 502095+D1[142]
            D1[139] = D1[140]- -50233
            D1[138] = D1[139]+1656518
            D1[136] = -654869+D1[138]
            D1[135] = {D1[134](D1[136])}
            D1[133] = D1[127](table.unpack(D1[135]))
            D1[121] = D1[118].Paragraph
            D1[126] = {[D1[128]]=D1[129],[D1[130]]=D1[131],[D1[132]]=D1[133]}
            D1[121] = D1[121](D1[118],D1[126])
            D1[126] = A()
            D1[127] = _F.fn_148
            _U.u_D1126 = D1[121]
            D1[121] = A()
            _U.u_D1121 = D1[127]
            D1[128] = 790997+-790996
            D1[129] = _F.fn_149
            D1[127] = D1[79](D1[128],D1[129])
            D1[127] = _U.u_E1
            D1[130] = _U.fn47
            D1[132] = _U.fn36
            D1[136] = 809558860%6802827
            D1[134] = -14108+D1[136]
            D1[133] = {D1[132](D1[134])}
            D1[131] = D1[130](table.unpack(D1[133]))
            D1[130] = _U.fn47
            D1[133] = _U.fn36
            D1[141] = 1035323+-1468535
            D1[139] = 990442+D1[141]
            D1[138] = D1[139]+2150823022
            D1[139] = 6273200415%25753665
            D1[137] = D1[138]%D1[139]
            D1[135] = 1662278337%D1[137]
            D1[134] = {D1[133](D1[135])}
            D1[132] = D1[130](table.unpack(D1[134]))
            D1[130] = _U.fn47
            D1[134] = _U.fn36
            D1[136] = 3257893863%13462337
            D1[135] = {D1[134](D1[136])}
            D1[133] = D1[130](table.unpack(D1[135]))
            D1[130] = _U.fn47
            D1[135] = _U.fn36
            D1[143] = -99626- -259984
            D1[141] = 1276648-D1[143]
            D1[139] = -630528+D1[141]
            D1[137] = -477292+D1[139]
            D1[136] = {D1[135](D1[137])}
            D1[134] = D1[130](table.unpack(D1[136]))
            D1[130] = _U.fn47
            D1[136] = _U.fn36
            D1[140] = -340417+423253
            D1[138] = -74195+D1[140]
            D1[137] = {D1[136](D1[138])}
            D1[135] = D1[130](table.unpack(D1[137]))
            D1[130] = _U.fn47
            D1[137] = _U.fn36
            D1[139] = 759172-750488
            D1[138] = {D1[137](D1[139])}
            D1[136] = D1[130](table.unpack(D1[138]))
            D1[130] = _U.fn47
            D1[138] = _U.fn36
            D1[140] = 433606239%4014793
            D1[139] = {D1[138](D1[140])}
            D1[137] = D1[130](table.unpack(D1[139]))
            D1[130] = _U.fn47
            D1[139] = _U.fn36
            D1[142] = -149537+1544461188
            D1[141] = D1[142]%12658222
            D1[140] = {D1[139](D1[141])}
            D1[138] = D1[130](table.unpack(D1[140]))
            D1[141] = _U.fn47
            D1[143] = _U.fn36
            D1[146] = 641177+848063937
            D1[145] = D1[146]%3422163
            D1[144] = {D1[143](D1[145])}
            D1[142] = D1[141](table.unpack(D1[144]))
            D1[139] = Enum[D1[142]]
            D1[140] = _U.fn47
            D1[142] = _U.fn36
            D1[146] = 475460+337609195
            D1[145] = D1[146]-572666
            D1[144] = D1[145]%12053702
            D1[143] = {D1[142](D1[144])}
            D1[141] = D1[140](table.unpack(D1[143]))
            D1[130] = D1[139][D1[141]]
            D1[139] = _U.fn47
            D1[141] = _U.fn36
            D1[145] = -1039307- -41086
            D1[143] = -989656-D1[145]
            D1[142] = {D1[141](D1[143])}
            D1[140] = D1[139](table.unpack(D1[142]))
            D1[129] = {[D1[131]]=D1[111];[D1[132]]=D1[133],[D1[134]]=D1[135],[D1[136]]=D1[137];[D1[138]]=D1[130],[D1[140]]=false}
            D1[128] = D1[127].CreateSettingsTab
            D1[128] = D1[128](D1[127],D1[107],D1[129])
            D1[128] = _U.fn47
            D1[130] = _U.fn36
            D1[133] = -380719+-13528
            D1[132] = D1[133]+402494
            D1[131] = {D1[130](D1[132])}
            D1[129] = D1[128](table.unpack(D1[131]))
            D1[128] = _F.fn_150
            D1[127][D1[129]] = D1[128]
            D1[130] = _U.fn47
            D1[132] = _U.fn36
            D1[136] = 367734- -262125
            D1[134] = -621345+D1[136]
            D1[133] = {D1[132](D1[134])}
            D1[131] = D1[130](table.unpack(D1[133]))
            D1[128] = _G[D1[131]]
            D1[127] = not D1[128]
            if D1[127] then _s = 1685 else _s = 1089 end
        elseif _s == 1005 then
            D1[47] = 90
            _s = 1385
        elseif _s == 1685 then
            _U.u_D133(_U.fn47(_U.fn36(8541)))
            D1[127] = _U.u_E1
            D1[129] = {[_U.fn47(_U.fn36(8589))]=_U.fn47(_U.fn36(8849));[_U.fn47(_U.fn36(8786))]=_U.fn47(_U.fn36(8415)),[_U.fn47(_U.fn36(8470))]=_U.fn47(_U.fn36(8725));[_U.fn47(_U.fn36(8627))]=5}
            D1[127]:Notify(D1[129])
            _s = 1089
        elseif _s == 1089 then
            N(M1)
            N(S1)
            N(X1)
            N(_1)
            N(E1)
            N(V1)
            N(W1)
            N(D1[1])
            N(U1)
            N(D1[2])
            N(P1)
            N(D1[8])
            N(Z1)
            N(D1[7])
            N(D1[11])
            N(D1[10])
            N(D1[12])
            N(D1[9])
            N(D1[4])
            N(D1[14])
            N(D1[6])
            N(D1[22])
            N(D1[25])
            N(D1[21])
            N(D1[20])
            N(D1[24])
            N(D1[23])
            N(D1[13])
            N(D1[30])
            N(D1[32])
            N(D1[28])
            N(D1[31])
            N(D1[26])
            N(D1[36])
            N(D1[35])
            N(D1[29])
            N(D1[27])
            N(D1[40])
            N(D1[39])
            N(D1[34])
            N(D1[41])
            N(D1[43])
            N(D1[46])
            N(D1[37])
            N(D1[47])
            N(D1[42])
            N(D1[45])
            N(D1[51])
            N(D1[52])
            N(D1[44])
            N(D1[49])
            N(D1[53])
            N(D1[55])
            N(D1[48])
            N(D1[57])
            N(D1[58])
            N(D1[56])
            N(D1[59])
            N(D1[33])
            N(D1[54])
            N(D1[63])
            N(D1[62])
            N(D1[65])
            N(D1[61])
            N(D1[70])
            N(D1[50])
            N(D1[69])
            N(D1[64])
            N(D1[68])
            N(D1[75])
            N(D1[71])
            N(D1[72])
            N(D1[81])
            N(D1[60])
            N(D1[80])
            N(D1[84])
            N(D1[73])
            N(D1[88])
            N(D1[86])
            N(D1[87])
            N(D1[82])
            N(D1[90])
            N(D1[83])
            N(D1[85])
            N(D1[89])
            N(D1[95])
            N(D1[91])
            N(D1[98])
            N(D1[93])
            N(D1[92])
            N(D1[99])
            N(D1[94])
            N(D1[102])
            N(D1[104])
            N(D1[101])
            N(D1[96])
            N(D1[77])
            N(D1[105])
            N(D1[103])
            N(D1[119])
            N(D1[122])
            N(D1[126])
            N(D1[121])
            N(_)
            N(D1[120])
            N(D1[123])
            N(S)
            N(D1[125])
            G = {}
            N(D1[124])
            N(T)
            _s = nil
        else
            _s = nil
        end
    end
end
