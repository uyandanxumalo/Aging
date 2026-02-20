- dashboard: test2222
  title: "   \t תחושה שיש על מי לסמוך (מגדר)"
  description: ''
  preferred_slug: yjm61A2fwNRxJDSr4UsytM
  layout: newspaper
  tabs:
  - name: ''
    label: ''
  elements:
  - title: תחושה שיש על מי לסמוך מגמה
    name: תחושה שיש על מי לסמוך מגמה
    model: aging
    explore: vw_data_by_gender_age_group
    type: looker_line
    fields: [dimension, sum_of_value, vw_data_by_gender_age_group.population]
    pivots: [vw_data_by_gender_age_group.population]
    filters:
      vw_data_by_gender_age_group.kpi: 'תחושה שיש על מי לסמוך: ישנם אנשים שעל עזרתם
        ניתן לסמוך בשעות משבר או מצוקה'
      vw_data_by_gender_age_group.population: גברים,נשים,סך הכל
      vw_data_by_gender_age_group.metric: גיל 65 ומעלה
    sorts: [vw_data_by_gender_age_group.population desc, dimension]
    limit: 500
    column_limit: 50
    dynamic_fields:
    - category: measure
      expression: ''
      label: Sum of Value
      value_format: 0.0\%
      value_format_name: __custom
      based_on: vw_data_by_gender_age_group.value
      _kind_hint: measure
      measure: sum_of_value
      type: sum
      _type_hint: number
    - category: dimension
      expression: "${vw_data_by_gender_age_group.year_string}"
      label: שנה
      value_format:
      value_format_name:
      dimension: dimension
      _kind_hint: dimension
      _type_hint: string
    x_axis_gridlines: false
    y_axis_gridlines: false
    show_view_names: false
    show_y_axis_labels: true
    show_y_axis_ticks: true
    y_axis_tick_density: default
    y_axis_tick_density_custom: 5
    show_x_axis_label: false
    show_x_axis_ticks: true
    y_axis_scale_mode: linear
    x_axis_reversed: false
    y_axis_reversed: false
    plot_size_by_field: false
    trellis: ''
    stacking: ''
    limit_displayed_rows: false
    legend_position: center
    point_style: circle
    show_value_labels: false
    label_density: 25
    x_axis_scale: ordinal
    y_axis_combined: true
    show_null_points: false
    interpolation: linear
    color_application:
      collection_id: aging-set-1
      palette_id: aging-set-1-categorical-0
      options:
        steps: 5
    y_axes: [{label: '', orientation: left, series: [{axisId: sum_of_value, id: סך
              הכל - sum_of_value, name: סך הכל}, {axisId: sum_of_value, id: נשים -
              sum_of_value, name: נשים}, {axisId: sum_of_value, id: גברים - sum_of_value,
            name: גברים}], showLabels: false, showValues: true, maxValue: 98, valueFormat: 0\%,
        unpinAxis: false, tickDensity: default, tickDensityCustom: 5, type: linear}]
    x_axis_zoom: false
    y_axis_zoom: false
    label_value_format: ''
    series_colors:
      סך הכל - sum_of_value: "#0C0C0C"
      נשים - sum_of_value: "#023ECA"
      גברים - sum_of_value: "#5F62F3"
    label_color: ["#22282D"]
    reference_lines: []
    advanced_vis_config: |-
      {
        chart: {},
        legend: {
          align: 'center',
          rtl: true,
          enabled: true,
          itemStyle: {
            color: 'var(--vis-color-text4)',
            fontWeight: 'normal',
          },
          itemHoverStyle: {
            color: 'var(--vis-color-text5)',
          },
          layout: 'horizontal',
          navigation: {
            activeColor: '#666666',
          },
          reversed: false,
          verticalAlign: 'bottom',
          useHTML: true,
        },
        tooltip: {
          useHTML: true,
          format: '<b><span style="font-size: 16px; font-weight: normal; color: {series.color}">{series.name}</span></br><b><span style="font-size: 16px; font-weight: normal">{point.name}</span></br><span style="font-size: 16px; font-weight: bold">{y}%</span>',
          backgroundColor: '#FFFFFF', // Set the background color to white
          style: {
            color: '#333333', // Set the text color
            fontSize: '12px', // Set the font size
            fontWeight: 'normal', // Set the font weight
            textAlign: 'center',
          },
          borderColor: '#cccccc', // Set the border color
          borderRadius: 12, // Set the border radius
          shadow: true, // Enable shadow
        },
        plotOptions: {
          series: {
            animation: false,
            // animation: {
            //   duration: 1800,
            //   easing: 'easeOutQuad'
            // }
          }
        },
        title: {
          text: 'תחושה שיש על מי לסמוך - נשים/גברים',
          align: 'right',
          verticalAlign: 'top', //'top', 'middle', 'bottom'
          style: {
            color: '#0C0C0C',
            fontsize: '16px',
            fontWeight: '600',
          }
        },
        subtitle: {
          text: 'נתון לפי קבוצת גיל נבחרת',
          align: 'right',
          verticalAlign: 'top', //'top', 'middle', 'bottom'
          style: {
            color: '#0C0C0C',
            fontSize: '14px',
            // fontWeight: '600',
          }
        },
        yAxis: [{
          endOnTick: true,
        }],
        series: [{
          name: 'סך הכל',

          dashStyle: 'dash'
        },]
      }
    ordering: none
    show_null_labels: false
    show_totals_labels: false
    show_silhouette: false
    totals_color: "#808080"
    column_spacing_ratio: 0.1
    hidden_pivots: {}
    defaults_version: 1
    hidden_fields: []
    note_state: collapsed
    note_display: above
    note_text: "'מרוצה' או 'מרוצה מאוד'"
    title_hidden: true
    listen:
      קבוצת גיל: vw_data_by_gender_age_group.metric
    row: 0
    col: 0
    width: 24
    height: 8
    tab_name: ''
  - title: " תחושה שיש על מי לסמוך שנת 2022"
    name: " תחושה שיש על מי לסמוך שנת 2022"
    model: aging
    explore: vw_data_by_gender_age_group
    type: looker_column
    fields: [sum, vw_data_by_gender_age_group.population, vw_data_by_gender_age_group.metric]
    pivots: [vw_data_by_gender_age_group.population]
    filters:
      vw_data_by_gender_age_group.kpi: 'תחושה שיש על מי לסמוך: ישנם אנשים שעל עזרתם
        ניתן לסמוך בשעות משבר או מצוקה'
      vw_data_by_gender_age_group.population: נשים יהודיות ואחרות,נשים ערביות,נשים
    sorts: [vw_data_by_gender_age_group.population, sum desc 0]
    limit: 500
    column_limit: 50
    dynamic_fields:
    - category: measure
      expression: ''
      label: אחוז
      value_format: 0.0\%
      value_format_name: __custom
      based_on: vw_data_by_gender_age_group.value
      _kind_hint: measure
      measure: sum
      type: sum
      _type_hint: number
    - category: dimension
      expression: "${vw_data_by_gender_age_group.year_string}"
      label: שנה
      value_format:
      value_format_name:
      dimension: dimension
      _kind_hint: dimension
      _type_hint: string
    x_axis_gridlines: false
    y_axis_gridlines: false
    show_view_names: false
    show_y_axis_labels: true
    show_y_axis_ticks: true
    y_axis_tick_density: default
    y_axis_tick_density_custom: 5
    show_x_axis_label: false
    show_x_axis_ticks: false
    y_axis_scale_mode: linear
    x_axis_reversed: false
    y_axis_reversed: false
    plot_size_by_field: false
    trellis: ''
    stacking: ''
    limit_displayed_rows: false
    legend_position: center
    point_style: circle_outline
    show_value_labels: false
    label_density: 25
    x_axis_scale: ordinal
    y_axis_combined: true
    ordering: none
    show_null_labels: true
    show_totals_labels: false
    show_silhouette: false
    totals_color: "#808080"
    color_application:
      collection_id: aging-set-2
      palette_id: aging-set-2-categorical-0
      options:
        steps: 5
    y_axes: [{label: '', orientation: left, series: [{axisId: sum, id: נשים - sum,
            name: נשים}, {axisId: sum, id: נשים יהודיות ואחרות - sum, name: נשים יהודיות
              ואחרות}, {axisId: sum, id: נשים ערביות - sum, name: נשים ערביות}], showLabels: false,
        showValues: true, maxValue: 97, valueFormat: 0\%, unpinAxis: false, tickDensity: default,
        tickDensityCustom: 5, type: linear}]
    x_axis_zoom: false
    y_axis_zoom: false
    label_value_format: ''
    series_colors:
      נשים - sum: "#0C0C0C"
      נשים יהודיות ואחרות - sum: "#456FAA"
      נשים ערביות - sum: "#5AA1CF"
    label_color: ["#22282D"]
    reference_lines: [{reference_type: line, line_value: max, range_start: max, range_end: min,
        margin_top: deviation, margin_value: mean, margin_bottom: deviation, label_position: right,
        color: "#000000", label: 'נשים: {{max}}'}]
    column_spacing_ratio: 0.1
    column_group_spacing_ratio: 0.4
    advanced_vis_config: |-
      {
        chart: {},
        tooltip: {
          useHTML: true,
          format: '<b><span style="font-size: 16px; font-weight: normal; color: {series.color}">{series.name}</span></br><span style="font-size: 16px; font-weight: bold">{y}%</span>',
          backgroundColor: '#FFFFFF', // Set the background color to white
          style: {
            color: '#333333', // Set the text color
            fontSize: '12px', // Set the font size
            fontWeight: 'normal', // Set the font weight
            textAlign: 'center',
          },
          borderColor: '#cccccc', // Set the border color
          borderRadius: 12, // Set the border radius
          shadow: true, // Enable shadow
        },
        legend: {
          align: 'center',
          rtl: true,
          enabled: true,
          itemStyle: {
            color: 'var(--vis-color-text4)',
            fontWeight: 'normal',
          },
          itemHoverStyle: {
            color: 'var(--vis-color-text5)',
          },
          layout: 'horizontal',
          reversed: true,
          verticalAlign: 'bottom',
          useHTML: true,
        },
        title: {
          text: 'תחושה שיש על מי לסמוך - נשים',
          align: 'right',
          verticalAlign: 'top', //'top', 'middle', 'bottom'
          style: {
            color: '#0C0C0C',
            fontsize: '16px',
            fontWeight: '600',
          }
        },
        subtitle: {
          text: 'נתון לפי שנה וקבוצת גיל נבחרות',
          align: 'right',
          verticalAlign: 'top', //'top', 'middle', 'bottom'
          style: {
            color: '#0C0C0C',
            fontSize: '14px',
            // fontWeight: '600',
          }
        },
        plotOptions: {
          column: {
            borderRadius: 12,
            // groupPadding: 0.1, // Space between groups of columns
            // pointPadding: 0.1,
            pointWidth: 120
          }
        },
        yAxis: [{
          endOnTick: true,
          plotLines: [{
            color: '#0C0C0C',
            dashStyle: 'LongDash', //'Dot', 'Dash'
            label: {
              align: 'right',
              rotation: 0,
              style: {
                backgroundColor: '#0C0C0C',
                border: 'solid 1px',
                borderRadius: '6px',
                fontSize: '14px',
                fontWeight: 400,
                margin: '0px',
                padding: '4px 6px',
                borderColor: '#0C0C0C',
                color: '#FFFFFF',
              },
              useHTML: true,
              verticalAlign: 'middle',
              x: 0, // 0
              y: -1,
            },
            width: 1,
            zIndex: 5,
          }, ],
        }],
        series: [
          {
            color: '#385C5C',
            data: [],
            dataLabels: {
              crop: false,
              enabled: false,
              overflow: 'none',
              style: {
                color: '#22282D',
                fontSize: '12px',
                fontWeight: 'bold',
                textOutline: 'none',
              },
            },
            events: {},
            id: 'נשים - 1 - sum',
            index: 0,
            legendIndex: 0,
            name: 'נשים',
            showInLegend: false,
            series: {
              data: [],
              xAxisType: 'category',
              yCategories: [],
              result: {},
              config: {},
              type: 'column',
              id: 'נשים - 1 - sum',
              legacyId: 'נשים',
              field: {},
              index: 0,
              isSilhouetted: false,
              legendIndex: 0,
              pivot: {
                key: 'נשים|FIELD|1',
                data: [],
                sort_values: {
                  'vw_data_by_gender_age_group.population': '1',
                },
                labels: {
                  'vw_data_by_gender_age_group.population': 'נשים',
                },
                is_total: false,
                metadata: {
                  'vw_data_by_gender_age_group.population': {
                    value: 'נשים',
                    sort_value: '1',
                  },
                },
              },
              numberOfSeries: 3,
              numberOfFields: 1,
            },
            states: {
              inactive: {
                opacity: 1,
              },
            },
            tooltip: {
              followPointer: true,
              stickOnContact: false,
              hideDelay: 0,
            },
            type: 'column',
            visible: false,
            yAxis: 0,
            zIndex: 2,
            zoneAxis: 'y',
            zones: [],
            stickyTracking: true,
            borderWidth: 0,
            groupPadding: 0.2,
            pointPadding: 0.05,
            hideStackedChartValueLabels: false,
          },
          {
            color: '#3A8C88',
            data: [],
            dataLabels: {
              crop: false,
              enabled: false,
              overflow: 'none',
              style: {
                color: '#22282D',
                fontSize: '12px',
                fontWeight: 'bold',
                textOutline: 'none',
              },
            },
            events: {},
            id: 'נשים ערביות - 2 - sum',
            index: 1,
            legendIndex: 1,
            name: 'נשים ערביות',
            series: {
              data: [],
              xAxisType: 'category',
              yCategories: [],
              result: {},
              config: {},
              type: 'column',
              id: 'נשים ערביות - 2 - sum',
              legacyId: 'נשים ערביות',
              field: {},
              index: 1,
              isSilhouetted: false,
              legendIndex: 1,
              pivot: {
                key: 'נשים ערביות|FIELD|2',
                data: [],
                sort_values: {
                  'vw_data_by_gender_age_group.population': '2',
                },
                labels: {
                  'vw_data_by_gender_age_group.population': 'נשים ערביות',
                },
                is_total: false,
                metadata: {
                  'vw_data_by_gender_age_group.population': {
                    value: 'נשים ערביות',
                    sort_value: '2',
                  },
                },
              },
              numberOfSeries: 3,
              numberOfFields: 1,
            },
            states: {
              inactive: {
                opacity: 1,
              },
            },
            tooltip: {
              followPointer: true,
              stickOnContact: false,
              hideDelay: 0,
            },
            type: 'column',
            visible: true,
            yAxis: 0,
            zIndex: 1,
            zoneAxis: 'y',
            zones: [],
            stickyTracking: true,
            borderWidth: 0,
            groupPadding: 0.2,
            pointPadding: 0.05,
            hideStackedChartValueLabels: false,
          },
          {
            color: '#71C0BE',
            data: [],
            dataLabels: {
              crop: false,
              enabled: false,
              overflow: 'none',
              style: {
                color: '#22282D',
                fontSize: '12px',
                fontWeight: 'bold',
                textOutline: 'none',
              },
            },
            events: {},
            id: 'נשים יהודיות ואחרות - vw_data_by_gender_age_group.sort_pop___null - sum',
            index: 2,
            legendIndex: 2,
            name: 'נשים יהודיות ואחרות',
            series: {
              data: [],
              xAxisType: 'category',
              yCategories: [],
              result: {},
              config: {},
              type: 'column',
              id: 'נשים יהודיות ואחרות - vw_data_by_gender_age_group.sort_pop___null - sum',
              legacyId: 'נשים יהודיות ואחרות',
              field: {},
              index: 2,
              isSilhouetted: false,
              legendIndex: 2,
              pivot: {
                key: 'נשים יהודיות ואחרות|FIELD|vw_data_by_gender_age_group.sort_pop___null',
                data: [],
                sort_values: {
                  'vw_data_by_gender_age_group.population': 'נשים יהודיות ואחרות',
                },
                labels: {
                  'vw_data_by_gender_age_group.population': 'נשים יהודיות ואחרות',
                },
                is_total: false,
                metadata: {
                  'vw_data_by_gender_age_group.population': {
                    value: 'נשים יהודיות ואחרות',
                    sort_value: null,
                  },
                },
              },
              numberOfSeries: 3,
              numberOfFields: 1,
            },
            states: {
              inactive: {
                opacity: 1,
              },
            },
            tooltip: {
              followPointer: true,
              stickOnContact: false,
              hideDelay: 0,
            },
            type: 'column',
            visible: true,
            yAxis: 0,
            zIndex: 0,
            zoneAxis: 'y',
            zones: [],
            stickyTracking: true,
            borderWidth: 0,
            groupPadding: 0.2,
            pointPadding: 0.05,
            hideStackedChartValueLabels: false,
          },
        ],

      }
    show_null_points: true
    interpolation: linear
    hidden_pivots: {}
    defaults_version: 1
    hidden_fields: []
    note_state: collapsed
    note_display: above
    note_text: "'מרוצה' או 'מרוצה מאוד'"
    title_hidden: true
    listen:
      קבוצת גיל: vw_data_by_gender_age_group.metric
      שנה: vw_data_by_gender_age_group.year_string
    row: 8
    col: 13
    width: 11
    height: 8
    tab_name: ''
  - title: " תחושה שיש על מי לסמוך שנת 2022"
    name: " תחושה שיש על מי לסמוך שנת 2022 (2)"
    model: aging
    explore: vw_data_by_gender_age_group
    type: looker_column
    fields: [sum, vw_data_by_gender_age_group.population, vw_data_by_gender_age_group.metric]
    pivots: [vw_data_by_gender_age_group.population]
    filters:
      vw_data_by_gender_age_group.kpi: 'תחושה שיש על מי לסמוך: ישנם אנשים שעל עזרתם
        ניתן לסמוך בשעות משבר או מצוקה'
      vw_data_by_gender_age_group.population: גברים יהודים ואחרים,גברים ערבים,גברים
    sorts: [vw_data_by_gender_age_group.population, sum desc 0]
    limit: 500
    column_limit: 50
    dynamic_fields:
    - category: measure
      expression: ''
      label: אחוז
      value_format: 0.0\%
      value_format_name: __custom
      based_on: vw_data_by_gender_age_group.value
      _kind_hint: measure
      measure: sum
      type: sum
      _type_hint: number
    - category: dimension
      expression: "${vw_data_by_gender_age_group.year_string}"
      label: שנה
      value_format:
      value_format_name:
      dimension: dimension
      _kind_hint: dimension
      _type_hint: string
    x_axis_gridlines: false
    y_axis_gridlines: false
    show_view_names: false
    show_y_axis_labels: true
    show_y_axis_ticks: true
    y_axis_tick_density: default
    y_axis_tick_density_custom: 5
    show_x_axis_label: false
    show_x_axis_ticks: false
    y_axis_scale_mode: linear
    x_axis_reversed: false
    y_axis_reversed: false
    plot_size_by_field: false
    trellis: ''
    stacking: ''
    limit_displayed_rows: false
    legend_position: center
    point_style: circle_outline
    show_value_labels: false
    label_density: 25
    x_axis_scale: ordinal
    y_axis_combined: true
    ordering: none
    show_null_labels: true
    show_totals_labels: false
    show_silhouette: false
    totals_color: "#808080"
    color_application:
      collection_id: aging-set-1
      palette_id: aging-set-1-categorical-0
      options:
        steps: 5
    y_axes: [{label: '', orientation: left, series: [{axisId: sum, id: גברים - sum,
            name: גברים}, {axisId: sum, id: גברים יהודים ואחרים - sum, name: גברים
              יהודים ואחרים}, {axisId: sum, id: גברים ערבים - sum, name: גברים ערבים}],
        showLabels: false, showValues: true, maxValue: 100, valueFormat: 0\%, unpinAxis: false,
        tickDensity: default, tickDensityCustom: 5, type: linear}]
    x_axis_zoom: false
    y_axis_zoom: false
    label_value_format: ''
    series_colors:
      גברים - sum: "#0C0C0C"
      גברים יהודים ואחרים - sum: "#023ECA"
      גברים ערבים - sum: "#5F62F3"
    label_color: ["#22282D"]
    reference_lines: [{reference_type: line, line_value: max, range_start: max, range_end: min,
        margin_top: deviation, margin_value: mean, margin_bottom: deviation, label_position: right,
        color: "#000000", label: 'גברים: {{max}}'}]
    column_spacing_ratio: 0.1
    column_group_spacing_ratio: 0.4
    advanced_vis_config: |-
      {
        chart: {},
        tooltip: {
          useHTML: true,
          format: '<b><span style="font-size: 16px; font-weight: normal; color: {series.color}">{series.name}</span></br><span style="font-size: 16px; font-weight: bold">{y}%</span>',
          backgroundColor: '#FFFFFF', // Set the background color to white
          style: {
            color: '#333333', // Set the text color
            fontSize: '12px', // Set the font size
            fontWeight: 'normal', // Set the font weight
            textAlign: 'center',
          },
          borderColor: '#cccccc', // Set the border color
          borderRadius: 12, // Set the border radius
          shadow: true, // Enable shadow
        },
        legend: {
          align: 'center',
          rtl: true,
          enabled: true,
          itemStyle: {
            color: 'var(--vis-color-text4)',
            fontWeight: 'normal',
          },
          itemHoverStyle: {
            color: 'var(--vis-color-text5)',
          },
          layout: 'horizontal',
          reversed: true,
          verticalAlign: 'bottom',
          useHTML: true,
        },
        title: {
          text: 'תחושה שיש על מי לסמוך - גברים',
          align: 'right',
          verticalAlign: 'top', //'top', 'middle', 'bottom'
          style: {
            color: '#0C0C0C',
            fontsize: '16px',
            fontWeight: '600',
          }
        },
        plotOptions: {
          column: {
            borderRadius: 12,
            // groupPadding: 0.1, // Space between groups of columns
            // pointPadding: 0.1,
            pointWidth: 120
          }
        },
        subtitle: {
          text: 'נתון לפי שנה וקבוצת גיל נבחרות',
          align: 'right',
          verticalAlign: 'top', //'top', 'middle', 'bottom'
          style: {
            color: '#0C0C0C',
            fontSize: '14px',
            // fontWeight: '600',
          }
        },
        yAxis: [{
          endOnTick: true,
          plotLines: [{
            color: '#0C0C0C',
            dashStyle: 'LongDash', //'Dot', 'Dash'
            label: {
              align: 'right',
              rotation: 0,
              style: {
                backgroundColor: '#0C0C0C',
                border: 'solid 1px',
                borderRadius: '6px',
                fontSize: '14px',
                fontWeight: 400,
                margin: '0px',
                padding: '4px 6px',
                borderColor: '#0C0C0C',
                color: '#FFFFFF',
              },
              useHTML: true,
              verticalAlign: 'middle',
              x: 0, // 0
              y: -1,
            },
            width: 1,
            zIndex: 5,
          }, ],
        }],
        series: [{
          name: 'גברים',
          type: 'column',
          visible: false,
          showInLegend: false
        }, {
          name: 'גברים יהודים ואחרים',
        }, {
          name: 'גברים ערבים'
        }]
      }
    show_null_points: true
    interpolation: linear
    hidden_pivots: {}
    defaults_version: 1
    hidden_fields: []
    note_state: collapsed
    note_display: above
    note_text: "'מרוצה' או 'מרוצה מאוד'"
    title_hidden: true
    listen:
      קבוצת גיל: vw_data_by_gender_age_group.metric
      שנה: vw_data_by_gender_age_group.year_string
    row: 8
    col: 0
    width: 11
    height: 8
    tab_name: ''
  filters:
  - name: שנה
    title: שנה
    type: field_filter
    default_value: '2022'
    allow_multiple_values: true
    required: false
    ui_config:
      type: dropdown_menu
      display: inline
      options:
      - '2022'
      - '2021'
      - '2020'
      - '2019'
      - '2018'
      - '2017'
      - '2016'
      - '2015'
    model: aging
    explore: vw_data_by_gender_age_group
    listens_to_filters: []
    field: vw_data_by_gender_age_group.year_string
  - name: קבוצת גיל
    title: קבוצת גיל
    type: field_filter
    default_value: גיל 65 ומעלה
    allow_multiple_values: true
    required: true
    ui_config:
      type: dropdown_menu
      display: inline
      options:
      - גיל 65 ומעלה
    model: aging
    explore: vw_data_by_gender_age_group
    listens_to_filters: []
    field: vw_data_by_gender_age_group.metric
