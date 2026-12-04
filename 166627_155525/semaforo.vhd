-- Lucas Silvestre - 155525; Miriã Evangelista - 166627
-- Semaforo 1: D_Almeida  2: P_Vargas_ida  3: P_Vargas_volta
-- (2) = verde, (1) = amarelo, (0) = vermelho

library ieee;
use ieee.std_logic_1164.all;

entity semaforo is
    generic ( CICLOS_1S : integer := 100000000 );  -- clock de 100 MHz 
    port (
        relogio, reiniciar : in  std_logic;
        botao_pedestre     : in  std_logic;
        D_Almeida          : out std_logic_vector(2 downto 0);
        P_Vargas_ida       : out std_logic_vector(2 downto 0);
        P_Vargas_volta     : out std_logic_vector(2 downto 0)
    );
end entity;

architecture behavior of semaforo is

    type estado is (SEGURANCA,
                    VERDE_ALMEIDA, AMARELO_ALMEIDA, VERMELHO_1,
                    VERDE_IDA,     AMARELO_IDA,     VERMELHO_2,
                    VERDE_VOLTA,   AMARELO_VOLTA,   VERMELHO_3);
    signal prox_estado, atual_estado : estado;

    constant VERDE    : std_logic_vector(2 downto 0) := "100";
    constant AMARELO  : std_logic_vector(2 downto 0) := "010";
    constant VERMELHO : std_logic_vector(2 downto 0) := "001";

    constant MEIO_SEGUNDO : integer := CICLOS_1S / 2;

    signal contador : integer range 0 to MEIO_SEGUNDO - 1 := 0;
    signal clk_1hz  : std_logic := '1';
    signal botao_1  : std_logic := '0';  -- sincronizadores do botao
    signal botao_2  : std_logic := '0';
    signal parada   : std_logic := '0';  -- parada de pedestre

begin

    -- divisor de frequencia
    process(relogio, reiniciar)
    begin
        if (reiniciar = '1') then
            contador <= 0;
            clk_1hz  <= '1';  -- a primeira borda de subida vem 1 s depois do reset
        elsif (rising_edge(relogio)) then
            if (contador = MEIO_SEGUNDO - 1) then
                contador <= 0;
                clk_1hz  <= not clk_1hz;
            else
                contador <= contador + 1;
            end if;
        end if;
    end process;

    -- botao do pedestre
    process(relogio, reiniciar)
    begin
        if (reiniciar = '1') then
            botao_1 <= '0';
            botao_2 <= '0';
            parada  <= '0';
        elsif (rising_edge(relogio)) then
            botao_1 <= botao_pedestre;
            botao_2 <= botao_1;
            if (botao_2 = '1') then
                -- nao liga a parada no mesmo instante em que clk_1hz sobe
                if not (clk_1hz = '0' and contador = MEIO_SEGUNDO - 1) then
                    parada <= '1';
                end if;
            elsif (clk_1hz = '1' and contador = 0) then
                parada <= '0';  -- libera logo depois da borda de clk_1hz
            end if;
        end if;
    end process;

    -- maquina de estados, parte sincrona
    process(clk_1hz, reiniciar)
    begin
        if (reiniciar = '1') then
            atual_estado <= SEGURANCA;
        elsif (rising_edge(clk_1hz)) then
            atual_estado <= prox_estado;
        end if;
    end process;

    -- maquina de estados, parte combinacional. Aqui decidimos as luzes e o proximo estado. Com parada em '1' tudo fica vermelho e a maquina continua no mesmo estado. Com '0' ela segue o ciclo.
    process(atual_estado, parada)
    begin
            case atual_estado is
                -- Aqui o sistema liga ou volta do reset, entao os tres ficam no vermelho.
                when SEGURANCA =>
                    if (parada = '1') then
                        prox_estado <= SEGURANCA;
                        D_Almeida      <= VERMELHO;
                        P_Vargas_ida   <= VERMELHO;
                        P_Vargas_volta <= VERMELHO;
                    else
                        prox_estado <= VERDE_ALMEIDA;
                        D_Almeida      <= VERMELHO;
                        P_Vargas_ida   <= VERMELHO;
                        P_Vargas_volta <= VERMELHO;
                    end if;

                -- A D_Almeida abre e as duas vias da P_Vargas esperam. Se o pedestre apertar o botao, fecha tudo e guarda este estado.
                when VERDE_ALMEIDA =>
                    if (parada = '1') then
                        prox_estado <= VERDE_ALMEIDA;
                        D_Almeida      <= VERMELHO;
                        P_Vargas_ida   <= VERMELHO;
                        P_Vargas_volta <= VERMELHO;
                    else
                        prox_estado <= AMARELO_ALMEIDA;
                        D_Almeida      <= VERDE;
                        P_Vargas_ida   <= VERMELHO;
                        P_Vargas_volta <= VERMELHO;
                    end if;

                -- Atencao na D_Almeida
                when AMARELO_ALMEIDA =>
                    if (parada = '1') then
                        prox_estado <= AMARELO_ALMEIDA;
                        D_Almeida      <= VERMELHO;
                        P_Vargas_ida   <= VERMELHO;
                        P_Vargas_volta <= VERMELHO;
                    else
                        prox_estado <= VERMELHO_1;
                        D_Almeida      <= AMARELO;
                        P_Vargas_ida   <= VERMELHO;
                        P_Vargas_volta <= VERMELHO;
                    end if;

                -- Um segundo com tudo fechado antes de abrir a P_Vargas_ida.
                when VERMELHO_1 =>
                    if (parada = '1') then
                        prox_estado <= VERMELHO_1;
                        D_Almeida      <= VERMELHO;
                        P_Vargas_ida   <= VERMELHO;
                        P_Vargas_volta <= VERMELHO;
                    else
                        prox_estado <= VERDE_IDA;
                        D_Almeida      <= VERMELHO;
                        P_Vargas_ida   <= VERMELHO;
                        P_Vargas_volta <= VERMELHO;
                    end if;

                -- Agora quem anda e a P_Vargas_ida.
                when VERDE_IDA =>
                    if (parada = '1') then
                        prox_estado <= VERDE_IDA;
                        D_Almeida      <= VERMELHO;
                        P_Vargas_ida   <= VERMELHO;
                        P_Vargas_volta <= VERMELHO;
                    else
                        prox_estado <= AMARELO_IDA;
                        D_Almeida      <= VERMELHO;
                        P_Vargas_ida   <= VERDE;
                        P_Vargas_volta <= VERMELHO;
                    end if;

                -- Atencao na P_Vargas_ida.
                when AMARELO_IDA =>
                    if (parada = '1') then
                        prox_estado <= AMARELO_IDA;
                        D_Almeida      <= VERMELHO;
                        P_Vargas_ida   <= VERMELHO;
                        P_Vargas_volta <= VERMELHO;
                    else
                        prox_estado <= VERMELHO_2;
                        D_Almeida      <= VERMELHO;
                        P_Vargas_ida   <= AMARELO;
                        P_Vargas_volta <= VERMELHO;
                    end if;

                -- Tudo fechado antes de abrir a P_Vargas_volta.
                when VERMELHO_2 =>
                    if (parada = '1') then
                        prox_estado <= VERMELHO_2;
                        D_Almeida      <= VERMELHO;
                        P_Vargas_ida   <= VERMELHO;
                        P_Vargas_volta <= VERMELHO;
                    else
                        prox_estado <= VERDE_VOLTA;
                        D_Almeida      <= VERMELHO;
                        P_Vargas_ida   <= VERMELHO;
                        P_Vargas_volta <= VERMELHO;
                    end if;

                -- Vez da P_Vargas_volta.
                when VERDE_VOLTA =>
                    if (parada = '1') then
                        prox_estado <= VERDE_VOLTA;
                        D_Almeida      <= VERMELHO;
                        P_Vargas_ida   <= VERMELHO;
                        P_Vargas_volta <= VERMELHO;
                    else
                        prox_estado <= AMARELO_VOLTA;
                        D_Almeida      <= VERMELHO;
                        P_Vargas_ida   <= VERMELHO;
                        P_Vargas_volta <= VERDE;
                    end if;

                -- Atencao na P_Vargas_volta.
                when AMARELO_VOLTA =>
                    if (parada = '1') then
                        prox_estado <= AMARELO_VOLTA;
                        D_Almeida      <= VERMELHO;
                        P_Vargas_ida   <= VERMELHO;
                        P_Vargas_volta <= VERMELHO;
                    else
                        prox_estado <= VERMELHO_3;
                        D_Almeida      <= VERMELHO;
                        P_Vargas_ida   <= VERMELHO;
                        P_Vargas_volta <= AMARELO;
                    end if;

                -- Tudo fechado mais uma vez. Depois o ciclo recomeca pela D_Almeida, sem passar pela seguranca.
                when VERMELHO_3 =>
                    if (parada = '1') then
                        prox_estado <= VERMELHO_3;
                        D_Almeida      <= VERMELHO;
                        P_Vargas_ida   <= VERMELHO;
                        P_Vargas_volta <= VERMELHO;
                    else
                        prox_estado <= VERDE_ALMEIDA;
                        D_Almeida      <= VERMELHO;
                        P_Vargas_ida   <= VERMELHO;
                        P_Vargas_volta <= VERMELHO;
                    end if;
            end case;
    end process;

end architecture;
'