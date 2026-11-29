const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const test = require('node:test');
const vm = require('node:vm');

const script = fs.readFileSync(path.join(__dirname, '..', 'script.js'), 'utf8');

function calculateKaprekar(digitCount, input) {
    const elements = {
        digitCount: { value: String(digitCount) },
        numberInput: { value: input },
        result: { innerHTML: '' }
    };

    const context = {
        document: {
            getElementById(id) {
                assert.ok(elements[id], `Unexpected element requested: ${id}`);
                return elements[id];
            }
        }
    };

    vm.runInNewContext(`${script}\ncalculateKaprekar();`, context, {
        filename: 'script.js'
    });

    return elements.result.innerHTML;
}

test('converges to representative Kaprekar constants', async (t) => {
    const cases = [
        { digits: 2, input: '10', result: '09' },
        { digits: 3, input: '100', result: '495' },
        { digits: 4, input: '1000', result: '6174' },
        { digits: 5, input: '10045', result: '53955' },
        { digits: 5, input: '10116', result: '59994' }
    ];

    for (const { digits, input, result } of cases) {
        await t.test(`${digits} digits: ${input} reaches ${result}`, () => {
            const html = calculateKaprekar(digits, input);

            assert.match(html, new RegExp(`<div class="step final">.*${result}.*</div>`));
        });
    }
});

test('marks an input that is already a Kaprekar constant as final', () => {
    const html = calculateKaprekar(4, '6174');

    assert.match(html, /<div class="step final">Départ : 6174<\/div>/);
});

test('preserves leading zeroes in the initial number and operations', () => {
    const html = calculateKaprekar(4, '1');

    assert.match(html, /Départ : 0001/);
    assert.match(html, /1000 - 0001 = 0999/);
    assert.match(html, /6174/);
});

test('rejects invalid input', async (t) => {
    const cases = [
        { input: '', error: 'Veuillez entrer un nombre\\.' },
        { input: '12a', error: 'chiffres uniquement' },
        { input: '12345', error: 'au maximum 4 chiffres' },
        { input: '7777', error: 'Tous les chiffres sont identiques' }
    ];

    for (const { input, error } of cases) {
        await t.test(`rejects ${JSON.stringify(input)}`, () => {
            assert.match(calculateKaprekar(4, input), new RegExp(error));
        });
    }
});

test('stops and reports when no listed constant is reached within the iteration limit', () => {
    const html = calculateKaprekar(5, '10000');

    assert.match(html, /Aucune constante de Kaprekar trouvée après le nombre maximum d'itérations/);
});

test('recognizes configured constants across all supported digit lengths', async (t) => {
    const cases = [
        { digits: 2, constant: '9', display: '09' },
        { digits: 3, constant: '495', display: '495' },
        { digits: 4, constant: '6174', display: '6174' },
        { digits: 5, constant: '53955', display: '53955' },
        { digits: 6, constant: '549945', display: '549945' },
        { digits: 7, constant: '5599944', display: '5599944' },
        { digits: 8, constant: '55999944', display: '55999944' },
        { digits: 9, constant: '559999944', display: '559999944' },
        { digits: 10, constant: '6317641599', display: '6317641599' }
    ];

    for (const { digits, constant, display } of cases) {
        await t.test(`${digits} digits: recognizes ${constant}`, () => {
            const html = calculateKaprekar(digits, constant);

            assert.match(html, new RegExp(`<div class="step final">Départ : ${display}<\\/div>`));
        });
    }
});
